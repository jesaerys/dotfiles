{ ... }:
{
  # The daemon (which reads only /etc/nix/nix.conf) must have this enabled, or
  # it silently drops the `impure-env` settings that clients send it. Enabling
  # it only in the user's nix.conf is not enough. See ./home/aws-nix.nix.
  nix.settings.experimental-features = [ "configurable-impure-env" ];
}
