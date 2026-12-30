{
  config,
  lib,
  pkgs-unstable,
  ...
}: let
  cfg = config.components.mediaDownloads;

  rdtclient = pkgs-unstable.callPackage ./rdtclient.nix {};

  rdtclientSettings = (pkgs-unstable.formats.json {}).generate "rdtclient-appsettings.json" {
    Logging.File = {
      Path = "/var/lib/rdtclient/rdtclient.log";
      FileSizeLimitBytes = 5242880;
      MaxRollingFiles = 5;
    };
    Database.Path = "/var/lib/rdtclient/rdtclient.db";
    Port = cfg.rdtclientPort;
    BasePath = null;
  };

  mkVirtualHost = domain: port: {
    ${domain}.locations."/" = {
      proxyTo = "http://127.0.0.1:${toString port}";
      proxyWebsockets = true;
      forwardAuth = true;
    };
  };
in {
  options.components.mediaDownloads = {
    enable = lib.mkEnableOption "Enable the TorBox media download component";

    rdtclientDomain = lib.mkOption {
      type = lib.types.str;
      default = "downloads.example.com";
      description = "The domain to use for the RDTClient admin UI";
    };

    cleanuparrDomain = lib.mkOption {
      type = lib.types.str;
      default = "cleanup.example.com";
      description = "The domain to use for the Cleanuparr admin UI";
    };

    rdtclientPort = lib.mkOption {
      type = lib.types.port;
      default = 6500;
      description = "The local port for the RDTClient API and UI";
    };

    cleanuparrPort = lib.mkOption {
      type = lib.types.port;
      default = 11011;
      description = "The local port for the Cleanuparr API and UI";
    };

    paths = {
      downloads = lib.mkOption {
        type = lib.types.str;
        default = "/srv/downloads";
        description = "The directory where RDTClient downloads completed files";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.components.reverseProxy.enable;
        message = "The reverse proxy component must be enabled to use media downloads";
      }
    ];

    users.groups.media = {};
    users.groups.rdtclient = {};

    users.users =
      {
        rdtclient = {
          isSystemUser = true;
          group = "rdtclient";
        };
      }
      // lib.optionalAttrs config.components.pvr.enable {
        sonarr.extraGroups = ["media"];
        radarr.extraGroups = ["media"];
      };

    systemd.tmpfiles.rules = [
      "d ${cfg.paths.downloads} 2775 rdtclient media -"
      "d ${cfg.paths.downloads}/movies 2775 rdtclient media -"
      "d ${cfg.paths.downloads}/tv 2775 rdtclient media -"
    ];

    systemd.services.rdtclient = {
      description = "RDTClient media download client";
      wantedBy = ["multi-user.target"];
      after = ["network-online.target"];
      wants = ["network-online.target"];
      unitConfig.RequiresMountsFor = cfg.paths.downloads;

      environment.HOME = "/var/lib/rdtclient";

      preStart = ''
        # RDTClient expects appsettings.json and wwwroot relative to its
        # working directory, while its state lives in the StateDirectory.
        ln -sfn ${rdtclientSettings} /var/lib/rdtclient/appsettings.json
        ln -sfn ${rdtclient}/lib/rdtclient/wwwroot /var/lib/rdtclient/wwwroot
      '';

      serviceConfig = {
        User = "rdtclient";
        Group = "rdtclient";
        SupplementaryGroups = ["media"];
        WorkingDirectory = "/var/lib/rdtclient";
        StateDirectory = "rdtclient";
        StateDirectoryMode = "0700";
        UMask = "0002";
        ExecStart = "${rdtclient}/bin/rdtclient";
        Restart = "on-failure";
        RestartSec = 5;

        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        ReadWritePaths = [cfg.paths.downloads];
      };
    };

    services.cleanuparr = {
      enable = true;
      package = pkgs-unstable.cleanuparr;
      settings = {
        BIND_ADDRESS = "127.0.0.1";
        PORT = cfg.cleanuparrPort;
      };
    };

    # Ensure that Radarr and Sonarr can delete/move downloaded files
    systemd.services.sonarr.serviceConfig = lib.mkIf config.components.pvr.enable {
      PrivateUsers = lib.mkForce false;
      UMask = lib.mkForce "0002";
    };
    systemd.services.radarr.serviceConfig = lib.mkIf config.components.pvr.enable {
      PrivateUsers = lib.mkForce false;
      UMask = lib.mkForce "0002";
    };

    # Restrict RDTClient to local listening only since it always listens on all addresses (for some godforsaken reason)
    networking.nftables.tables.media-downloads-private = lib.mkIf config.networking.nftables.enable {
      family = "inet";
      content = ''
        chain input {
          type filter hook input priority -10; policy accept;
          iifname != "lo" tcp dport ${toString cfg.rdtclientPort} drop
        }
      '';
    };

    components.reverseProxy.hosts =
      (mkVirtualHost cfg.rdtclientDomain cfg.rdtclientPort)
      // (mkVirtualHost cfg.cleanuparrDomain cfg.cleanuparrPort);
  };
}
