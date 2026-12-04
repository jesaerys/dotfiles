# Machine-specific nix-darwin settings for the WBD MacBook Pro.
{ self, ... }:
{
  # Check `darwin-rebuild changelog` before changing this:
  system.stateVersion = 6;

  # Set Git commit hash for darwin-version:
  system.configurationRevision = self.rev or self.dirtyRev or null;

  nixpkgs.hostPlatform = "aarch64-darwin";

  # Transition mechanism related to https://github.com/nix-darwin/nix-darwin/issues/1457:
  system.primaryUser = "jsimones";
}
