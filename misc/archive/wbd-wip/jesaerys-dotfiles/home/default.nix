# Home Manager settings for all machines. Host-specific values (username,
# stateVersion, ...) belong in the machine config, not here.
{ pkgs, ... }:
{
  imports = [
    ./direnv.nix
    ./git.nix
    ./nix.nix
    ./shell.nix
  ];

  programs.home-manager.enable = true;
  news.display = "silent";

  home.packages = [
    pkgs.nix-impure-env
    pkgs.nixfmt
    pkgs.shellcheck
  ];

  xdg = {
    enable = true;
    localBinInPath = true;
  };
}
