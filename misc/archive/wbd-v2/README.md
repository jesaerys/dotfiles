# config

Nix flake for my personal configuration of WBD MacBooks using [nix-darwin] and
[Home Manager].

Prerequisites:

- Root privileges on the machine

- A GitHub personal access token (PAT) that nix can use. Any token with
  read-only access to public repos will do. The token type (fine-grained or
  classic) doesn't matter. It should be safe to have no expiration. Copy the PAT
  value and then run,

  ```sh
  echo "access-tokens = github.com=$(pbpaste)" >> ~/.config/nix/nix.conf
  ```

- WBD provides each developer an AWS Bedrock bearer token for Claude. The
  installed configuration expects this token to be available in the macOS
  keychain, so first copy it and then run the following:

  ```sh
  security add-generic-password -a claude -s claude -w "$(pbpaste)"
  ```

<!--
TODO: maybe have a WBD-specific installer script "wizard" thing that checks for
the prerequisites and guides the user through setting them up before calling
bootstrap?
-->

Install using [bootstrap]:

```sh
curl -fsSL https://raw.githubusercontent.com/jesaerys/config/main/bootstrap \
| sh -s -- https://github.com/jacobsimones/config $HOME/github.com/jacobsimones/config
```

<!--
NOTE:
-f, --fail: Fail with no output at all on HTTP errors
-s, --silent: Silent/quiet mode; don't show progress meter or error messages
-S, --show-error: With -s, make curl show an error message if it fails
-L, --location: Follow redirects

TODO: check the final curl url.
-->

## Applying changes

The system config (nix-darwin) and the home config (Home Manager) are applied
independently:

- System changes (`configuration.nix`) require sudo:

  ```sh
  sudo darwin-rebuild switch --flake .#main
  ```

- Home changes (`home.nix`) do not; Home Manager runs standalone:

  ```sh
  home-manager switch --flake .#jsimones
  ```

Home Manager is intentionally *not* embedded in the nix-darwin system config, so
home changes can be applied quickly and without root.

[boostrapper]: https://github.com/jesaerys/config/blob/master/bootstrap
[Home Manager]: https://github.com/nix-community/home-manager
[nix-darwin]: https://github.com/nix-darwin/nix-darwin
