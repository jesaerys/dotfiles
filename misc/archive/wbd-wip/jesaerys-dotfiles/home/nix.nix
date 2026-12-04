{ pkgs, ... }:
{
  nix = {
    # Standalone home-manager needs an explicit package to generate the
    # per-user nix.conf; nix-darwin provided this default when home-manager
    # was embedded in the system config.
    package = pkgs.nix;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Cancel any prompt customizations from Nix; use startup file instead:
      bash-prompt-prefix = "";
      bash-prompt = "";
      bash-prompt-suffix = "";
    };

    # A mutable, unmanaged file for settings that change often or are secret
    # (e.g., `extra-access-tokens`, or `extra-impure-env` lines written by
    # nix-impure-env):
    extraOptions = ''
      !include nix.custom.conf
    '';
  };
}
