{ config, pkgs, ... }:

let
  aws-login = pkgs.callPackage ../../packages/aws-login/default.nix { };
in
{
  home.stateVersion = "26.05";
  home.username = "jsimones";
  home.homeDirectory = "/Users/jsimones";

  home.packages = [
    pkgs.kind
    aws-login
  ];
}

# TODO: Is there anything I can do with ~/.config/nix/nix.conf? (It contains a
# github.com PAT that's needed to use nix without hitting API limits.)
# * Not sure if home-manager can handle config for nix itself
# * Even if it can, not sure how to handle secrets
