# wbd-wip

The two-repo setup I was moving `wbd-v2` toward when I left WBD (Dec 2026).
It was never finished: the directories below are snapshots of what each repo
*would* contain, not repos that existed in this form.

- [`jesaerys-dotfiles/`](./jesaerys-dotfiles): what `jesaerys/dotfiles` would
  become. A single flake with the base config for any machine. It exports
  `homeModules.default`, `darwinModules.default`, `overlays.default` (custom
  packages, currently just `nix-impure-env`), and the generic `bootstrap`
  script.
- [`jacobsimones-dotfiles/`](./jacobsimones-dotfiles): what
  `jacobsimones/dotfiles` would become. The WBD machine config, which takes the
  base flake as its `base` input and adds `wbd/` (AWS/Okta, Claude via
  Bedrock, work git credentials, the impure-env daemon setting) and
  `hosts/main/` (username, `stateVersion`, ...).

Snapshot sources: `jesaerys/dotfiles` branch `rewrite` (3f14529, minus
`misc/`) and `jacobsimones/config` at 07808f3. Afterward I renamed `config` to
`jacobsimones/dotfiles` in the README and pointed the `base` input at
`github:jesaerys/dotfiles`.

## Design decisions

- **The base is a library; machine configs consume it.** The machine config
  owns the top-level flake (the thing you `switch` against) because only it
  knows the username, host, and `stateVersion`. Dependencies point only from
  work to personal: `jesaerys/dotfiles` never mentions anything WBD.
- **One flake per repo.** No per-directory or per-package flakes, and no
  `path:../..` inputs. Packages are plain `callPackage` files wired in by an
  overlay, and dev shells and tests are outputs of the root flake. Each repo
  has a single nixpkgs (`base.inputs.nixpkgs.follows = "nixpkgs"`).
- **`aarch64-darwin` only**, set once per flake. No multi-system plumbing.
- **Standalone Home Manager.** It isn't embedded in nix-darwin, so a bare
  `home-manager switch` works without sudo. This relies on two things:
  `~/.config/home-manager` linked to the machine repo (bootstrap does this),
  and the output being named after the username
  (`homeConfigurations.<username>`). The darwin config is
  `darwinConfigurations.main`, because the work laptop's hostname is assigned
  by WBD's device management.
- **Lix only to install.** Bootstrap installs Lix for its installer and
  uninstaller. After that, nix-darwin manages `pkgs.nix`.
- **Claude Code is installed as a plain package.** `~/.claude` is never managed
  by Nix, since Claude edits its own config. `settings.json` (with
  `CLAUDE_CODE_USE_BEDROCK=1`) is created by hand.
- **Secrets go in `~/.config/nix/nix.custom.conf`.** It's an unmanaged file
  holding the GitHub token and the credentials `nix-impure-env` writes. The
  generated `nix.conf` includes it, and bootstrap reads it via `NIX_CONFIG`
  until that `nix.conf` exists.
- **Cross-repo dev loop:**
  `home-manager switch --override-input base ~/github.com/jesaerys/dotfiles`
  tries uncommitted base changes without pushing.

## What was verified (on the WBD laptop)

- Applied for real: the `wbd/` + base modules, while they still lived in one
  repo, via `darwin-rebuild switch` and `home-manager switch`.
- After the split, the two-repo version built a byte-identical home
  generation (the darwin closure and `/etc` were identical, too). So did this
  archived copy, with `base` overridden to `./jesaerys-dotfiles`.
- The daemon fix (`configurable-impure-env` in `wbd/darwin.nix`) works: AWS
  credentials from `refresh-aws-creds-to-nix` reach fixed-output builds.
  Before the fix, the daemon silently dropped them.
- The `gimme-aws-creds` overlay (an okta 2.9.13 pin replacing a whole second
  nixpkgs from the unmerged PR) builds, passes its tests, and runs.
- `nix-impure-env` tests pass (`nix build .#checks.aarch64-darwin.nix-impure-env`).

## Not verified / loose ends

- **Bootstrap was never run end to end** with these changes. The changes are:
  locked tool versions via `--inputs-from`, the `~/.config/home-manager` link,
  and the `NIX_CONFIG` handling. The script was linted, and only the
  `NIX_CONFIG` loader was tested in isolation.
- **`jacobsimones-dotfiles/flake.lock` is stale for `base`.** It still pins a
  local `git+file` path. After setting up the real repos, run
  `nix flake update base`.
- **`nix flake check` reports "0 flake checks"**, so build checks explicitly
  as above.
- **`nix-impure-env` only checks prerequisites on the client side**
  (`nix config show`). That's why it never warned that the daemon was ignoring
  `impure-env`.
- **The prerequisites wizard was never written.** It's the TODO in the
  WBD README.

## To use it

1. Copy `jesaerys-dotfiles/` over the root of `jesaerys/dotfiles` (keeping
   `misc/`) and push.
2. Put `jacobsimones-dotfiles/` in the machine repo, adjust `wbd/` and
   `hosts/main/` for the new job/machine, and run `nix flake update base`.
3. On the new machine:
   `curl -fsSL https://raw.githubusercontent.com/jesaerys/dotfiles/main/bootstrap | bash -s -- <machine-repo-url> <clone-dir>`.
