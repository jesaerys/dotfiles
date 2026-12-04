# Feed AWS credentials to the nix builder (for CodeArtifact) via nix-impure-env.
#
# `configurable-impure-env` must be enabled for both the client (here) and the
# daemon (../darwin.nix); without the latter, the daemon silently ignores the
# `impure-env` settings sent by the client.
{ ... }:
{
  nix.settings.experimental-features = [ "configurable-impure-env" ];

  # NOTE: not using indented string literals here because the newlines cause
  # parse errors in the shell when aliases are composed.
  home.shellAliases = {
    # Store the credentials already cached for the foo-engineer profile:
    aws-creds-to-nix =
      "aws configure export-credentials --profile 000000000000-foo-engineer --format env"
      + " | nix-impure-env -c ~/.config/nix/nix.custom.conf";

    # Refresh the foo-engineer credentials:
    refresh-aws-creds =
      "gimme-aws-creds --roles arn:aws:iam::000000000000:role/foo-engineer";

    # Refresh the foo-engineer credentials first, then store them:
    refresh-aws-creds-to-nix = "refresh-aws-creds && aws-creds-to-nix";
  };
}
