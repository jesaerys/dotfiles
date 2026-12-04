# nix-impure-env

Provide environment variables to the Nix builder in multi-user mode.

In short, this utility converts a set of environment variables (defined in
"dotenv" or JSON format) into `extra-impure-env` settings, printing them to
stdout or writing them to a Nix configuration file. This is handy for feeding
values that change often---such as AWS credentials, access tokens, etc.---to
fixed-output derivations without hand-editing `nix.conf`.

For full usage, examples, and other details, run:

```sh
nix-impure-env --help-all
```

<!-- TODO:
- Maybe the full --help-all guide should go here and --help should just be for
  usage and options?
- I think a really short usage example, maybe a `console` block` showing how
  stdin is transformed to stdout, would be compelling. Something that's "worth a
  thousand words" so it's easy to see what this is about without having to read
  a bunch of stuff.
- Maybe include an example for folks who use awsctx? (Though that's not just one
  project; rather, it's an idea that many people have a different take on:
  - https://github.com/aurphillus/awsctx
  - https://github.com/dtennander/awsctx
  - https://github.com/hiro-o918/awsctx
  - https://github.com/kadenbarlow/awsctx
  - search "awsctx" in github for even more...
  )
-->

## Installation

As a flake input:

<!-- TODO: check this url -->
```nix
{
  inputs.nix-impure-env.url = "github:jacobsimones/config?dir=pkgs/nix-impure-env";
  # ...
}
```

Then reference `nix-impure-env.packages.${system}.default` wherever you build
your package set (e.g. add it to `home.packages` or `environment.systemPackages`).

To run it once without installing:

```sh
nix run github:jacobsimones/config?dir=pkgs/nix-impure-env -- --help-all
```

Or use it interactively in a Nix shell:

```sh
nix shell github:jacobsimones/config?dir=pkgs/nix-impure-env
```


## Development

All commands below are run from this directory (`pkgs/nix-impure-env`).

### Dev shell

Enter a shell with the runtime dependencies (`docopts`, `dotenvx`, `jq`) plus
`bats` and `shellcheck`:

```sh
nix develop
```

Inside the dev shell:

```sh
# Run the script directly:
./bin/nix-impure-env --help-all

# Run the test suite against the in-tree script:
bats tests/

# Lint:
shellcheck bin/nix-impure-env
```

### Via the flake

These run against the built package in a pinned environment (no dev shell
needed):

```sh
# Run the tool:
nix run .# -- --help-all

# Run the tests:
nix build .#tests
# or, as part of all flake checks:
nix flake check
```
