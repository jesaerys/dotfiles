{ self, system, lib, ... }:
let
  meta = {
    # Check `darwin-rebuild changelog` before changing this:
    system.stateVersion = 6;

    # Set Git commit hash for darwin-version:
    system.configurationRevision = self.rev or self.dirtyRev or null;

    # Platform the configuration will be used on:
    nixpkgs.hostPlatform = system;

    # Transition mechanism related to https://github.com/nix-darwin/nix-darwin/issues/1457:
    system.primaryUser = "jsimones";
  };

  nix = {
    nix = {
      settings = {
        # Anyone with sudo privileges might as well be a trusted user.
        # As a side note, only trusted users can have their `impure-env`
        # settings sent to the builder.
        trusted-users = [ "@admin" ];
      };
      extraOptions = ''
        !include nix.custom.conf
      '';
    };
  };

  settings = {
    # Enable touch ID for sudo:
    security.pam.services.sudo_local.touchIdAuth = true;

    # TODO: macOS settings?
    # Or targets.darwin in home-manager?
  };
in
lib.mkMerge [
  meta
  nix
  settings
]
