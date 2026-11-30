{
  config,
  lib,
  ...
}: let
  cfg = config.components.federation;
in {
  options.components.federation = {
    enable = lib.mkEnableOption "Enable the ID token federation component";

    url = lib.mkOption {
      type = lib.types.str;
      description = "The URL of the Tailfed API";
    };
  };

  config = lib.mkIf cfg.enable {
    services.tailfed.client = {
      enable = true;
      settings.url = cfg.url;
    };
  };
}
