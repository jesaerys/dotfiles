{
  description = "configuration for WBD MacBook Pro";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Base config for all my machines. To try uncommitted changes to it:
    #   home-manager switch --override-input base ~/github.com/jesaerys/dotfiles
    base = {
      url = "github:jesaerys/dotfiles";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      base,
      ...
    }:
    let
      system = "aarch64-darwin";

      # The two layers of this config: `base` (the flake input) is what I'd
      # want on any machine; `wbd` is only for WBD machines. Both expose the
      # same shape: `{ homeModules, darwinModules, overlays, ... }`.
      wbd = import ./wbd;

      # nixpkgs configured for the standalone home-manager configuration.
      #
      # home-manager is run standalone (see `homeConfigurations` below) rather
      # than embedded in the nix-darwin system config. This means changes to
      # home.nix can be applied with a plain `home-manager switch` — no sudo and
      # no full `darwin-rebuild`. The trade-off is that we can't use
      # home-manager's `useGlobalPkgs` (which reuses the nixpkgs configured by
      # nix-darwin), so home-manager needs its own nixpkgs instance here, with
      # the overlays and unfree allowances that the home packages require.
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          base.overlays.default
          wbd.overlays.default
        ];
        config.allowUnfreePredicate =
          pkg: builtins.elem (nixpkgs.lib.getName pkg) wbd.unfreePackages;
      };
    in
    {
      # Using "main" instead of the host name because the host name is assigned
      # by WBD's device management; this output is a catch-all for all hosts.
      # Apply with: sudo darwin-rebuild switch --flake .#main
      darwinConfigurations.main = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit self; };
        modules = [
          base.darwinModules.default
          wbd.darwinModules.default
          ./hosts/main/darwin.nix
        ];
      };

      # Standalone home-manager configuration; see
      # https://nix-community.github.io/home-manager/index.xhtml#sec-flakes-standalone
      #
      # The attribute name must be the username: with ~/.config/home-manager
      # linked to this repo, a bare `home-manager switch` looks up
      # `homeConfigurations."$USER"`.
      homeConfigurations.jsimones = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          base.homeModules.default
          wbd.homeModules.default
          ./hosts/main/home.nix
        ];
      };
    };
}
