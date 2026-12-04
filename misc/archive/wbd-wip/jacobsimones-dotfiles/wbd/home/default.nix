# Home Manager settings for WBD machines, layered on top of the base config.
{ ... }:
{
  imports = [
    ./aws-nix.nix
    ./claude.nix
    ./git.nix
    ./okta.nix
    ./packages.nix
  ];
}
