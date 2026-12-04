{
  writeShellApplication,
  lib,
  dotenvx,
  docopts,
  jq,
}:

writeShellApplication {
  name = "nix-impure-env";
  derivationArgs.version = "0.1.0";
  meta = {
    description = "Provide environment variables to the Nix builder in multi-user mode";
    platforms = lib.platforms.all;
  };
  text = builtins.readFile ./bin/nix-impure-env;
  runtimeInputs = [
    dotenvx
    docopts
    jq
  ];
  bashOptions = [ ]; # All settings are in the script source
}
