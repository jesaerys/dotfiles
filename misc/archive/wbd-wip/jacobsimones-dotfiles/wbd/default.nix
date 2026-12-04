{
  homeModules.default = ./home;
  darwinModules.default = ./darwin.nix;
  overlays.default = import ./overlay.nix;

  # Unfree packages used by the WBD modules:
  unfreePackages = [
    "acli"
    "claude-code"
    "docker-sbx"
  ];
}
