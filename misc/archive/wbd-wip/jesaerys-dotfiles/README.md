# jesaerys/dotfiles

Base configuration that I want on any machine, as a Nix flake of
[Home Manager] and [nix-darwin] modules plus custom packages.

This repo doesn't configure any machine by itself. Each machine (or group of
machines) has its own config repo whose flake takes this one as an input,
adds its own modules, and defines the actual `homeConfigurations` and
`darwinConfigurations`. The dependency only points one way: machine configs
know about this repo, never the reverse.

## Outputs

- `homeModules.default`: Home Manager modules (`./home`): shell, git, nix,
  direnv
- `darwinModules.default`: nix-darwin module (`./darwin.nix`)
- `overlays.default`: custom packages (`./pkgs`, wired up in `./overlay.nix`);
  the modules expect this overlay to be applied
- `packages`, `checks`, `devShells`: for developing the custom packages

Host-specific values (username, `stateVersion`, `system.primaryUser`, ...) are
never set here; they belong in the machine config.

## Using it from a machine config

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    base = {
      url = "github:jesaerys/dotfiles";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # ... home-manager, nix-darwin
  };

  outputs = { nixpkgs, home-manager, base, ... }: {
    # The attribute name should be the username, so a bare
    # `home-manager switch` finds it:
    homeConfigurations.<username> = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "aarch64-darwin";
        overlays = [ base.overlays.default ];
      };
      modules = [ base.homeModules.default ./home.nix ];
    };
  };
}
```

To try uncommitted changes to this repo from a machine config without pushing:

```sh
home-manager switch --override-input base ~/github.com/jesaerys/dotfiles
```

Once happy, push here and run `nix flake update base` in the machine config.

## Bootstrapping a new machine

[`bootstrap`](./bootstrap) installs Nix (via Lix), clones a machine config
repo, and applies it with nix-darwin and Home Manager:

```sh
curl -fsSL https://raw.githubusercontent.com/jesaerys/dotfiles/main/bootstrap \
| bash -s -- <machine-config-repo-url> <clone-dir>
```

The machine config must provide `darwinConfigurations.main` and
`homeConfigurations.<username>`. Bootstrap links `~/.config/home-manager` to
the clone, so afterward a bare `home-manager switch` works. Settings in
`~/.config/nix/nix.custom.conf` (e.g., `extra-access-tokens`) are honored
during bootstrap if the file already exists.

## Developing packages

```sh
nix develop .#nix-impure-env                         # dev shell
nix build .#checks.aarch64-darwin.nix-impure-env -L  # run the tests
```

[Home Manager]: https://github.com/nix-community/home-manager
[nix-darwin]: https://github.com/nix-darwin/nix-darwin
