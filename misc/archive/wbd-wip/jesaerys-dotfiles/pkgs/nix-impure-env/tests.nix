# Runs the bats regression suite against the built package. Exposed as a flake
# check (`nix flake check`, or `nix build .#checks.aarch64-darwin.nix-impure-env`).
{
  runCommand,
  bats,
  nix-impure-env,
}:

runCommand "nix-impure-env-tests" { nativeBuildInputs = [ bats ]; } ''
  export NIX_IMPURE_ENV_BIN="${nix-impure-env}/bin/nix-impure-env"
  bats "${./tests/nix-impure-env.bats}"
  touch "$out"
''
