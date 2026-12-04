{ pkgs, ... }:
{
  home.packages = [
    pkgs.acli
    pkgs.awscli2
    pkgs.gh
    pkgs.gimme-aws-creds
    pkgs.kind
    pkgs.docker-sbx # (Docker Desktop not installed via home-manager)
  ];
}
