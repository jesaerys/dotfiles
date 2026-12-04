{
  description = "Home Manager configuration for MacBook Pro 18,1 (work)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal common config via GitHub
    dotfiles-common = {
      url = "github:jesaerys/dotfiles?dir=modules/common";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Work-specific modules via path (same repo)
    dotfiles-work = {
      url = "path:../../modules/work";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Package overrides
    # gimme-aws-creds is currently broken. The fix hasn't been merged yet, so
    # need to override:
    # - https://github.com/NixOS/nixpkgs/issues/494067
    # - https://github.com/NixOS/nixpkgs/pull/494062
    nixpkgs-gimme-aws-creds-fix.url = "github:NixOS/nixpkgs/pull/494062/head";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      dotfiles-common,
      dotfiles-work,
      nixpkgs-gimme-aws-creds-fix,
      ...
    }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system}.extend (final: prev: {
        gimme-aws-creds = nixpkgs-gimme-aws-creds-fix.legacyPackages.${system}.gimme-aws-creds;
      });
      lib = pkgs.lib;
    in
    {
      homeConfigurations."jsimones" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        modules = [
          {
            nixpkgs.config.allowUnfreePredicate =
              pkg: builtins.elem (lib.getName pkg) [ "claude-code" ];
          }
          dotfiles-common.homeManagerModules.default
          dotfiles-work.homeManagerModules.default
          ./home.nix
        ];
      };
    };
}
