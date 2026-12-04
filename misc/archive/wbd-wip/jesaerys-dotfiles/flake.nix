{
  description = "Base configuration for all my machines: Home Manager and nix-darwin modules, custom packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "aarch64-darwin";

      # Only used for this flake's own package/check/devShell outputs. Machine
      # configs build their own nixpkgs and apply `overlays.default` to it.
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ self.overlays.default ];
      };
    in
    {
      # The modules don't take anything from this flake (custom packages come
      # in via the overlay), so they're plain paths.
      homeModules.default = ./home;
      darwinModules.default = ./darwin.nix;
      overlays.default = import ./overlay.nix;

      packages.${system} = {
        inherit (pkgs) nix-impure-env;
      };

      checks.${system} = {
        nix-impure-env = pkgs.callPackage ./pkgs/nix-impure-env/tests.nix { };
      };

      devShells.${system} = {
        nix-impure-env = pkgs.mkShell {
          inputsFrom = [ pkgs.nix-impure-env ];
          packages = [
            pkgs.dotenvx
            pkgs.docopts
            pkgs.jq
            pkgs.bats
            pkgs.shellcheck
          ];
        };
      };
    };
}
