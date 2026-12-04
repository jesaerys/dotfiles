# jacobsimones/dotfiles

Nix flake for my personal configuration of WBD MacBooks using [nix-darwin] and
[Home Manager].

Prerequisites:

- Root privileges on the machine

- A GitHub personal access token (PAT) that nix can use. Any token with
  read-only access to public repos will do. The token type (fine-grained or
  classic) doesn't matter. It should be safe to have no expiration. Copy the PAT
  value and then run,

  ```sh
  mkdir -p ~/.config/nix \
  && echo "extra-access-tokens = github.com=$(pbpaste)" >> ~/.config/nix/nix.custom.conf
  ```

  This is the token's permanent home: the generated `nix.conf` includes
  `nix.custom.conf`, and bootstrap reads it directly until that `nix.conf`
  exists.

- WBD provides each developer an AWS Bedrock bearer token for Claude. The
  installed configuration expects this token to be available in the macOS
  keychain, so first copy it and then run the following:

  ```sh
  security add-generic-password -a claude -s claude -w "$(pbpaste)"
  ```

  Claude also needs to be told to use Bedrock. `~/.claude/settings.json` is
  intentionally not managed by Nix (Claude edits it on the fly), so create it by
  hand with at least:

  ```json
  { "env": { "CLAUDE_CODE_USE_BEDROCK": "1" } }
  ```

<!--
TODO: maybe have a WBD-specific installer script "wizard" thing that checks for
the prerequisites and guides the user through setting them up before calling
bootstrap?
-->

Install using [bootstrap]:

```sh
curl -fsSL https://raw.githubusercontent.com/jesaerys/dotfiles/main/bootstrap \
| bash -s -- https://github.com/jacobsimones/dotfiles $HOME/github.com/jacobsimones/dotfiles
```

<!--
NOTE:
-f, --fail: Fail with no output at all on HTTP errors
-s, --silent: Silent/quiet mode; don't show progress meter or error messages
-S, --show-error: With -s, make curl show an error message if it fails
-L, --location: Follow redirects

-->

## Layout

- [jesaerys/dotfiles] (the `base` flake input): stuff I'd want on any machine
- `wbd/`: stuff only for WBD machines, layered on top of `base`
- `hosts/main/`: machine-specific values (username, `stateVersion`, ...)

`flake.nix` composes the three.

## Applying changes

The system config (nix-darwin) and the home config (Home Manager) are applied
independently:

- System changes (`*/darwin.nix`) require sudo:

  ```sh
  sudo darwin-rebuild switch --flake .#main
  ```

- Home changes (`*/home/`) do not; Home Manager runs standalone:

  ```sh
  home-manager switch
  ```

  This works because bootstrap links `~/.config/home-manager` to this repo, and
  Home Manager picks `homeConfigurations."$USER"` by default.

Home Manager is intentionally *not* embedded in the nix-darwin system config, so
home changes can be applied quickly and without root.

## Changing the base config

To try uncommitted changes in a local clone of [jesaerys/dotfiles]:

```sh
home-manager switch --override-input base ~/github.com/jesaerys/dotfiles
```

Once happy, push them and then pick them up here with `nix flake update base`.

[bootstrap]: https://github.com/jesaerys/dotfiles/blob/main/bootstrap
[jesaerys/dotfiles]: https://github.com/jesaerys/dotfiles
[Home Manager]: https://github.com/nix-community/home-manager
[nix-darwin]: https://github.com/nix-darwin/nix-darwin
