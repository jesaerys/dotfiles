{ pkgs, ... }:
{
  home.packages = [
    pkgs.awscli2
    pkgs.gimme-aws-creds
  ];
}
