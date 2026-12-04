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

This package is provided by the overlay in `base/overlay.nix`; with the overlay
applied, it's available as `pkgs.nix-impure-env` (e.g., add it to
`home.packages`). It's also exposed as a flake output:

```sh
nix run .#nix-impure-env -- --help-all  # from the repo root
```

## Development

Enter a shell with the runtime dependencies (`docopts`, `dotenvx`, `jq`) plus
`bats` and `shellcheck` (from the repo root):

```sh
nix develop .#nix-impure-env
```

Inside the dev shell, from this directory:

```sh
# Run the script directly:
./bin/nix-impure-env --help-all

# Run the test suite against the in-tree script:
bats tests/

# Lint:
shellcheck bin/nix-impure-env
```

To run the tests against the built package in a pinned environment (from the
repo root):

```sh
nix build .#checks.aarch64-darwin.nix-impure-env -L
```
