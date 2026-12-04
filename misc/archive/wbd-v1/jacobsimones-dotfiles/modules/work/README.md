# Work-Specific Home Manager Modules

Work-specific configuration for Discovery Digital infrastructure and tooling.

## What's Included

- **AWS/Okta**: Configuration for WBD AWS SSO via Okta
  - gimme-aws-creds for credential management
  - AWS CLI configuration
- **Git**: Work identity (jacobsimones) for discovery-digital organization
- **Claude Code**: AWS Bedrock integration for enterprise Claude access

## Usage

Within jacobsimones/dotfiles (using path reference):

```nix
{
  inputs = {
    dotfiles-work = {
      url = "path:../../modules/work";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { dotfiles-work, ... }: {
    modules = [
      dotfiles-work.homeManagerModules.default
    ];
  };
}
```

## Module Structure

- `programs/aws.nix` - AWS CLI and gimme-aws-creds
- `programs/claude.nix` - Claude Code with Bedrock
- `programs/git.nix` - Work git identity
- `programs/okta.nix` - Okta SSO configuration
