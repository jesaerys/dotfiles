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
    base-bash-libs = {
      url = "path:./pkgs/base-bash-libs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-impure-env = {
      url = "path:./pkgs/nix-impure-env";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "base-bash-libs/flake-utils";
    };
    # TODO: I want all flakes to use the same dependencies (so the same dep
    # doesn't show up multiple times in flake.lock), but the `follows` are
    # starting to get a little out of control... is there a better design, or is
    # this just how it's done?

    # WBD only:
    # gimme-aws-creds is currently broken. This is a known issue with a PR:
    # - https://github.com/NixOS/nixpkgs/issues/494067
    # - https://github.com/NixOS/nixpkgs/pull/494062
    # The PR hasn't been merged yet, but the its nixpkgs revision can be used to
    # make an overlay:
    nixpkgs-for-gimme-aws-creds.url = "github:NixOS/nixpkgs/pull/494062/head";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      base-bash-libs,
      nix-impure-env,
      nixpkgs-for-gimme-aws-creds,
      ...
    }:
    let
      system = "aarch64-darwin";

      # Custom package space:
      mypkgs = {
        base-bash-libs = base-bash-libs.packages.${system}.default;
        nix-impure-env = nix-impure-env.packages.${system}.default;
      };

      # nixpkgs configured for the standalone home-manager configuration.
      #
      # home-manager is run standalone (see `homeConfigurations` below) rather
      # than embedded in the nix-darwin system config. This means changes to
      # home.nix can be applied with a plain `home-manager switch` — no sudo and
      # no full `darwin-rebuild`. The trade-off is that we can't use
      # home-manager's `useGlobalPkgs` (which reuses the nixpkgs configured by
      # nix-darwin), so home-manager needs its own nixpkgs instance here, with
      # the overlay and unfree allowances that the home packages require.
      pkgs = import nixpkgs {
        inherit system;

        overlays = [
          (self: super: {
            gimme-aws-creds = nixpkgs-for-gimme-aws-creds.legacyPackages.${system}.gimme-aws-creds;
          })
        ];

        config.allowUnfreePredicate =
          pkg: builtins.elem (nixpkgs.lib.getName pkg) [
            "acli"
            "claude-code"
            "docker-sbx"
          ];
      };
    in
    {
      # Using "main" instead of the host name because this flake is not
      # host-specific; this output is a catch-all for all hosts.
      # Apply with: sudo darwin-rebuild switch --flake .#main
      darwinConfigurations.main = nix-darwin.lib.darwinSystem {
        inherit system;
        specialArgs = { inherit self system; };
        modules = [
          ./configuration.nix
        ];
      };

      # Standalone home-manager configuration; see
      # https://nix-community.github.io/home-manager/index.xhtml#sec-flakes-standalone
      # Apply with: home-manager switch --flake .#jsimones
      homeConfigurations.jsimones = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit mypkgs; };
        modules = [ ./home.nix ];
      };
    };
}

# TODO:
#
# - Right now this is a monorepo, but it needs to be organized such that
#   it could easily be split into multiple repos:
#
#   - base/common nix-darwin and home-manager configs: stuff I'd want on any
#     machine
#
#   - nix-darwin and home-manager configs for wbd machines: stuff that only
#     applies to wbd machines.
#
#   One challenge with this is that host and username are somewhat arbitrary; if
#   I were given a new machine, the host name would be different, and there's
#   not even a guarantee that I'd get the same username. Both
#   `darwinConfigurations` and `homeConfigurations` require an attribute that's
#   supposed to match the host name and username, respectively. Apparently it
#   still works to use "main" for the host name, although I haven't tested this
#   yet for the username. Even so, the username "jsimones" is hardcoded in both
#   configuration.nix and home.nix. It may be impossible to set up a fresh
#   system without first changing the username. Not sure how to solve this,
#   though.
#
#   Also needs to be split off:
#
#   - base-bash-libs (base/common) and nix-impure-env (wbd). More generally,
#     I need a smooth way to bring in custom packages. Right now each one is
#     a flake input, but this doesn't seem sustainable in terms of making sure
#     all inputs are using constistent versions of nixpkgs and other
#     dependencies. Do I need to make an overlay for base/common packages
#     and another overlay for wbd packages? (If I did that, then I'd want a good
#     namespacing system to make sure nothing clashes between the overlays or
#     with nixpkgs itself.) I can still write each package as a flake, because
#     that's nice for development.
