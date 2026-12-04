{ pkgs }:

pkgs.writeShellApplication {
  name = "aws-login";
  runtimeInputs = [ pkgs.awscli2 pkgs.gimme-aws-creds pkgs.gnused ];
  text = ''
    usage() {
      cat <<'EOF'
    Usage: aws-login [options]

    Refresh AWS credentials for the "wbd-foo-admin-/foo-engineer" profile
    and update ~/.config/nix/nix.conf so Nix can use them to access CodeArtifact.

    Options:
      -h, --help   Show this help text and exit.
    EOF
    }

    case "''${1:-}" in
      -h|--help)
        usage
        exit 0
        ;;
    esac

    # Log in to AWS:
    gimme-aws-creds --roles arn:aws:iam::000000000000:role/foo-engineer

    # Get the new credentials:
    export AWS_PROFILE=wbd-foo-admin-/foo-engineer
    AWS_ACCESS_KEY_ID=$(aws configure get aws_access_key_id)
    AWS_SECRET_ACCESS_KEY=$(aws configure get aws_secret_access_key)
    AWS_SESSION_TOKEN=$(aws configure get aws_session_token)

    # Verify that we got credentials:
    if [ -z "$AWS_ACCESS_KEY_ID" ] || [ -z "$AWS_SECRET_ACCESS_KEY" ] || [ -z "$AWS_SESSION_TOKEN" ]; then
      echo "Error: Failed to retrieve AWS credentials" >&2
      exit 1
    fi

    # Create a new nix.conf if needed:
    NIX_CONF_PATH="$HOME/.config/nix/nix.conf"
    if [ ! -f "$NIX_CONF_PATH" ]; then
      mkdir -p "$(dirname "$NIX_CONF_PATH")"
      touch "$NIX_CONF_PATH"
      for var in AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN; do
        echo "extra-impure-env = $var=" >> "$NIX_CONF_PATH"
      done
    fi

    # Update nix.conf:
    sed \
      -e "s|^extra-impure-env = AWS_ACCESS_KEY_ID=.*|extra-impure-env = AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID|" \
      -e "s|^extra-impure-env = AWS_SECRET_ACCESS_KEY=.*|extra-impure-env = AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY|" \
      -e "s|^extra-impure-env = AWS_SESSION_TOKEN=.*|extra-impure-env = AWS_SESSION_TOKEN=$AWS_SESSION_TOKEN|" \
      "$NIX_CONF_PATH" > "$NIX_CONF_PATH.tmp" || {
        echo "Error: Failed to update $NIX_CONF_PATH" >&2
        rm -f "$NIX_CONF_PATH.tmp"
        exit 1
      }
    mv "$NIX_CONF_PATH.tmp" "$NIX_CONF_PATH"
  '';
}
