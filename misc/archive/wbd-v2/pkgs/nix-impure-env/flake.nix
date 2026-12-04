{
  description = "Provide environment variables to the Nix builder in multi-user mode";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        runtimeInputs = [
          pkgs.dotenvx
          pkgs.docopts
          pkgs.jq
        ];

        nix-impure-env = pkgs.writeShellApplication {
          name = "nix-impure-env";
          derivationArgs.version = "0.1.0"; # TODO: is this the correct way to set the version?
          meta = {
            description = "Provide environment variables to the Nix builder in multi-user mode";
            platforms = pkgs.lib.platforms.all;
          };
          text = builtins.readFile ./bin/nix-impure-env;
          inherit runtimeInputs;
          bashOptions = [ ]; # All settings are in the script source
        };

        # Runs the bats regression suite against the built package. Exposed as a
        # package (`nix build .#tests`) and as a flake check (`nix flake check`).
        tests = pkgs.runCommand "nix-impure-env-tests" {
          nativeBuildInputs = [ pkgs.bats ];
        } ''
          export NIX_IMPURE_ENV_BIN="${nix-impure-env}/bin/nix-impure-env"
          bats "${./tests/nix-impure-env.bats}"
          touch "$out"
        '';
      in
      {
        packages = {
          default = nix-impure-env;
          inherit nix-impure-env tests;
        };

        checks = {
          inherit tests;
        };

        devShells.default = pkgs.mkShell {
          buildInputs = runtimeInputs ++ [
            pkgs.bats
            pkgs.shellcheck
          ];
        };
      }
    );
}
