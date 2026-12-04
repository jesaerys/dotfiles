# Setup for MacBook Pro (M1 Pro, 16-inch, 2021)

## Software

### Basics

- Firefox, signing in to get synced settings
  - Signed in to Bitwarden, started saving logins for WBD things (SSO, GitHub
    and recovery codes, ...)
  - Not all settings synced
    - Default search engine: DuckDuckGo
    - Disables search suggestions
    - Vertical tabs
- VSCode, signing in via GitHub (jesaerys) to get synced settings
  - Ran command Shell Command: Install `code` command in PATH
- Command line tools (`xcode-select --install`)
- Spotify

> **NOTE:** I installed Karabiner-Elements, but it doesn't work because the
> driver extension can't be loaded due to MDM.

### Nix

- Nix, using the usual recommended multi-user installation.
  - Enabled flakes by adding `experimental-features = nix-command flakes` to
    `~/.config/nix/nix.conf`

I have other tools like `jq`, `awscli`, and whatnot. They're pretty trivial to
add as needed with `nix-env -i`.

> **NOTE:** I've actually been using Determinate Nix since I wrote this because
> it has a nicer installer/uninstaller. But recently DetNix stopped installing
> upstream nix (I haven't upgraded yet), so I'll probably check out Lix instead
> at some point.

- Home Manager:
  https://nix-community.github.io/home-manager/index.xhtml#sec-flakes-standalone
  (`nix run home-manager/master -- init --switch`)

## MacOS configuration

> **NOTE:** Worth checking out nix-darwin?

### System settings

- _Battery_
  - _Options_
    - Disable _Slightly dim the display on battery_
- _General_
  - _Date & Time_
    - Disable _Set time zone automatically using your current location_ because
      the VPN seems to make my computer think it's in New York.
    - Choose Chicago as the closest city.
- _Accessibility_
  - _Zoom_
    - Enable _Use scroll gesture with modifier keys to zoom_
  - _Spoken Content_
    - Enable _Speak selection_ (pick a system voice that seems good)
- _Appearance_
  - _Appearance_: _Auto_
  - _Accent color_ and _Highlight color_: _Graphite_
- _Desktop & Dock_
- Manually removed almost everything from the dock
- Enable _Automatically hide and show the Dock_
- Disable _Show suggested and recent apps in Dock_
- _Spotlight_
  - Disable _Siri Suggestions and Websites_
  - Disable _Help Apple Improve Search_
- _Touch ID & Password_
  - Add a fingerprint
- _Keyboard_
  - _Key repeate rate_: fast
- _Trackpad_
  - _Point & Click_
    - Enable _Tap to click_
  - _Text Input_, _Input Sources_, U.S., _Edit…_
    - Disable _Add period with double-space_
  - _Scroll & Zoom_
    - Enable _Natural scrolling_

### Finder settings

- _General_
  - Hide _Hard disks_ from desktop
  - _New Finder windows show_: jsimones
- _Sidebar_
  - Hide Recents
  - Show jsimones

## SSH

Created an SSH key `~/.ssh/id_ed25519.work` for my work GitHub account,
jacobsimones, using the usual guide
https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent.

Enabled SSO for the SSH key in my settings page on GitHub.

## Dotfiles

- Symlink the home-manager stuff into `~/.config/home-manager`:

  ```sh
  mkdir -p ~/.config/home-manager \
    && ln -si $PWD/home.nix $PWD/flake.nix $PWD/flake.lock ~/.config/home-manager
  ```

- Apply the configuration with `home-manager switch`
