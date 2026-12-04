# jacobsimones/dotfiles

Work-specific Nix/Home Manager configuration that extends personal dotfiles with work tooling.

## Structure

- `modules/work/` - Work-specific modules (AWS, Okta, Claude Bedrock)
- `packages/` - Work-specific packages (aws-login)
- `machines/` - Machine-specific configurations

## Bootstrap New Machine

1. Install Nix:
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
   ```

2. Clone and apply:
   ```bash
   git clone https://github.com/jacobsimones/dotfiles.git ~/github.com/jacobsimones/dotfiles
   cd ~/github.com/jacobsimones/dotfiles/machines/<machine-name>
   nix run home-manager/master -- switch --flake .
   ```

## Architecture

This repository builds on [jesaerys/dotfiles](https://github.com/jesaerys/dotfiles) common modules:

```
Work Configuration = Personal Common + Work Modules + Machine-Specific
```

- **Personal Common** (from jesaerys/dotfiles): Base shell, git, and tooling
- **Work Modules**: AWS/Okta authentication, work git identity, Claude Bedrock
- **Machine-Specific**: Per-machine packages and overrides

## Development Workflow

### Testing Local Changes

```bash
cd ~/github.com/jacobsimones/dotfiles/machines/MacBookPro18,1
home-manager switch --flake .
```

### Updating Personal Common Config

```bash
cd ~/github.com/jacobsimones/dotfiles/machines/MacBookPro18,1
nix flake update dotfiles-common  # Pulls latest from jesaerys/dotfiles
home-manager switch --flake .
```

## What's Included

From personal common:
- Zsh with custom prompt
- Git configuration with credential helpers
- Direnv, jq, shellcheck
- git-as identity manager

From work modules:
- AWS CLI and gimme-aws-creds
- aws-login script for credential refresh
- Claude Code with Bedrock integration
- Work git identity (jacobsimones)
- Okta AWS SSO configuration
