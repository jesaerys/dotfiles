## Configuring a new machine

The overall sequence is to install Nix, clone the config repo, and then apply
the config.

The only potential issue is cloning the config repo without any prior git setup,
as the desired git config is stored in the repo to be cloned.

If the config repo is public, then there's no issue. GitHub allows cloning
public repos anonymously, so just clone with HTTPS using the built-in `git`
program.

If the config repo is private, then the easiest way forward is to use a personal
access token (PAT) with read-only access to the repo.

To create a PAT (if needed),

- Log in to github.com as jacobsimones
- Go to Settings > Developer Settings > Personal Access Tokens > Fine-grained
  tokens > Generate new token
- Enter the following:
  - Token name: "tmp" (or whatever)
  - Resource owner: "jacobsimones"
  - Expiration: "7 days" (or whatever; expiration recommended, this token is
    only for bootstrapping a new machine)
  - Repository access: either "All repositories" or "Only select repositories"
  - Permissions > Add Permissions
    - Select "Contents"
    - Make sure "Access: Read-only" is selected
  - Generate token

Clone the repo with HTTPS, and git will prompt for credentials. Enter
`jacobsimones` for the username and paste the generated PAT for the password.

Other approaches:
- Set up an SSH key and clone with SSH. But between the details of key
  management (creating a new one versus getting an existing one copied onto the
  machine) and temporarily configuring SSH/git to use the key, this ends up
  being a fair amount more work. Setting up a new PAT doesn't take that long and
  requires zero config on the machine.
- Split public and private details into separate repos, clone the public one
  anonymously first to set up git and then clone the private one. But splitting
  repos is not ideal.


---

```
, so future configuration updates can be applied using,

  sudo darwin-rebuild switch --flake <config-dir>#main

Or to reapply the remote configuration,

  sudo darwin-rebuild switch --flake <repo-url>#main

```

---

```
sudo darwin-uninstaller  # This should mv all /etc/foo.before-nix-darwin to /etc/foo
/nix/nix-installer uninstall
rm -rf <config-dir>
```

---

```nix
{ ... }:

# macOS system defaults — equivalent to running `defaults write` imperatively.
# All settings are nullable; set to null to leave the macOS default in place.
# Run `darwin-rebuild switch` after changing any value.

{
  # ── Dock ──────────────────────────────────────────────────────────────────
  system.defaults.dock = {
    autohide = true;
    autohide-delay = 0.0;
    autohide-time-modifier = 0.2;
    tilesize = 48;
    show-recents = false;
    minimize-to-application = true;
    orientation = "bottom";
    mru-spaces = false; # Don't rearrange spaces based on recent use
  };

  # ── Finder ────────────────────────────────────────────────────────────────
  system.defaults.finder = {
    AppleShowAllExtensions = true;
    AppleShowAllFiles = false;
    FXPreferredViewStyle = "Nlsv"; # List view
    FXEnableExtensionChangeWarning = false;
    ShowPathbar = true;
    ShowStatusBar = true;
    _FXSortFoldersFirst = true;
  };

  # ── Global (NSGlobalDomain) ───────────────────────────────────────────────
  system.defaults.NSGlobalDomain = {
    # Key repeat speed (lower = faster)
    KeyRepeat = 2;
    InitialKeyRepeat = 15;

    # Disable press-and-hold accent menu in favour of key repeat
    ApplePressAndHoldEnabled = false;

    # Natural scroll direction
    "com.apple.swipescrolldirection" = true;

    # Disable automatic text corrections
    NSAutomaticCapitalizationEnabled = false;
    NSAutomaticDashSubstitutionEnabled = false;
    NSAutomaticPeriodSubstitutionEnabled = false;
    NSAutomaticQuoteSubstitutionEnabled = false;
    NSAutomaticSpellingCorrectionEnabled = false;

    # Save dialogs expanded by default
    NSNavPanelExpandedStateForSaveMode = true;
    NSNavPanelExpandedStateForSaveMode2 = true;

    # Use metric units (change to false for Fahrenheit/inches)
    AppleMetricUnits = 1;
    AppleMeasurementUnits = "Centimeters";
    AppleTemperatureUnit = "Celsius";
  };

  # ── Trackpad ──────────────────────────────────────────────────────────────
  system.defaults.trackpad = {
    Clicking = true; # Tap to click
    TrackpadThreeFingerDrag = false;
  };

  # ── Screen capture ────────────────────────────────────────────────────────
  system.defaults.screencapture = {
    location = "~/Desktop";
    type = "png";
  };

  # ── Misc ──────────────────────────────────────────────────────────────────
  system.defaults.LaunchServices.LSQuarantine = true;
}
```

---

Document acli for wbd?

- `acli auth login`, starts auth flow in browser
- Choose `wbdprod.atlassian.net`
- Click "Accept"

---

## Before installing `gh`

```console
% git config --show-origin --get-all credential.helper
file:/nix/store/01258rj9fvamcl4bf7yjffysmwyvd72i-git-2.54.0/etc/gitconfig       osxkeychain
file:/Users/jsimones/.config/git/config /nix/store/7hcaczvinxc0w6dfp9vjsink2ykwm9ag-git-credential-oauth-0.17.2/bin/git-credential-oauth
```

`~/.config/git/config` managed by home-manager, no existing `/etc/gitconfig`.

## Install and set up `gh`

Moved existing config out of the way with `mv ~/.config/git/config{,.bak}`.

```console
% gh auth login
? Where do you use GitHub? GitHub.com
? What is your preferred protocol for Git operations on this host? HTTPS
? Authenticate Git with your GitHub credentials? Yes
? How would you like to authenticate GitHub CLI? Login with a web browser

! First copy your one-time code: AA87-8376
Press Enter to open https://github.com/login/device in your browser... 
✓ Authentication complete.
- gh config set -h github.com git_protocol https
✓ Configured git protocol
✓ Logged in as jacobsimones
```

```console
% git config --show-origin --get-all credential.helper
file:/nix/store/01258rj9fvamcl4bf7yjffysmwyvd72i-git-2.54.0/etc/gitconfig       osxkeychain
```

No new `~/.config/git/config` or `/etc/gitconfig`.
