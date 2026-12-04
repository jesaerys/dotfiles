# nix-darwin settings for all machines. Host-specific values (stateVersion,
# primaryUser, ...) belong in the machine config, not here.
{ ... }:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Anyone with sudo privileges might as well be a trusted user. As a side
    # note, only trusted users can have their `impure-env` settings sent to the
    # builder.
    trusted-users = [ "@admin" ];
  };

  # Enable touch ID for sudo:
  security.pam.services.sudo_local.touchIdAuth = true;
}
