{
  description = "My homelab configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # TODO: remove once staging is merged into master and nixpkgs-unstable is updated
    nixpkgs-authentik.url = "github:akrantz01/nixpkgs/cryptography-update";

    nixpkgs-nginx.url = "github:akrantz01/nixpkgs/0bb8272318b4ca41bf0edc6224df3e3e3046b70d";

    # Duplicate because I don't have the time to deal with upgrading every application
    nixpkgs-tf.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-compat.url = "github:edolstra/flake-compat";

    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere/1.13.0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    tailfed = {
      url = "github:akrantz01/tailfed/v2.1.0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    tangled = {
      url = "git+https://tangled.org/tangled.org/core";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.flake-compat.follows = "flake-compat";
      # Disable useless monorepo inputs
      inputs.actor-typeahead-src.follows = "";
      inputs.fenix.follows = "";
      inputs.htmx-src.follows = "";
      inputs.htmx-ws-src.follows = "";
      inputs.ibm-plex-mono-src.follows = "";
      inputs.inter-fonts-src.follows = "";
      inputs.lucide-src.follows = "";
      inputs.mermaid-src.follows = "";
    };
  };

  outputs = inputs @ {
    disko,
    nixpkgs,
    nixpkgs-unstable,
    nixpkgs-tf,
    nixos-anywhere,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
    pkgs-unstable = import nixpkgs-unstable {inherit system;};
    pkgs-tf = import nixpkgs-tf {inherit system;};

    terragrunt = pkgs-tf.terragrunt.overrideAttrs (prev: {
      version = "1.2.3";
      src = prev.src.override {hash = "sha256-ApOe11aLVVbBipwtGHV0a9XJKPjjmM0iJF3sOyUyyno=";};
      vendorHash = "sha256-JHosTB6gytQuo2TfuBuNRgC+4Kmj1Oo/YImlm6EEmj4=";
    });
  in {
    nixosConfigurations = import ./hosts inputs;

    devShells.${system}.default = pkgs.mkShell {
      packages =
        (with pkgs-unstable; [
          alejandra
          bashInteractive
          copier
          disko.packages.${system}.default
          just
          nix-diff
          nixos-anywhere.packages.${system}.default
          nixos-rebuild
          ssh-to-age
          sops
          tflint
          yamllint
        ])
        ++ [pkgs-tf.opentofu terragrunt];

      shellHook = ''
        alias j=just
      '';
    };
  };
}
