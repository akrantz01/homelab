{...}: {
  imports = [
    ./atproto-pds.nix
    ./atuin.nix
    ./authentik
    ./backblaze.nix
    ./continuous-deployment.nix
    ./database.nix
    ./federation.nix
    ./karakeep.nix
    ./git.nix
    ./mealie
    ./media-downloads
    ./meilisearch.nix
    ./miniflux.nix
    ./pvr.nix
    ./reverse-proxy.nix
    ./streaming.nix
    ./tangled.nix
    ./torrent
    ./vaultwarden.nix
    ./vpn.nix
  ];
}
