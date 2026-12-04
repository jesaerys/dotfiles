{ pkgs, ... }:
{
  # NOTE: re: authentication for Claude:
  #
  # This module installs Claude Code and sets up the shell to load the Bedrock
  # bearer token from the macOS keychain. It deliberately does NOT manage
  # `~/.claude/settings.json` (or anything else under `~/.claude`): Claude Code
  # edits its own config on the fly, which doesn't work when the file is a
  # read-only link into the nix store. Instead, `~/.claude/settings.json` is
  # maintained by hand and must contain at least:
  #
  # ```json
  # { "env": { "CLAUDE_CODE_USE_BEDROCK": "1" } }
  # ```
  #
  # The config also assumes that the WBD-issued token has been added to the
  # keychain. To do this, first copy it and then run the following:
  #
  # ```sh
  # security add-generic-password -a claude -s claude -w "$(pbpaste)"
  # ```
  #
  # Background:
  #
  # WBD provides each developer access to Claude with a bearer token for AWS
  # Bedrock. To use this token, CLAUDE_CODE_USE_BEDROCK must be enabled and
  # the token must be stored in AWS_BEARER_TOKEN_BEDROCK. This can be
  # accomplished in a few different ways:
  #
  # - Set both CLAUDE_CODE_USE_BEDROCK and AWS_BEARER_TOKEN_BEDROCK in
  #   `~/.claude/settings.json`. This works well in principle because Claude
  #   will read these settings regardless of how it's run (CLI or VSCode
  #   extension). Unfortunately, including those settings in
  #   `programs.claude-code.settings` would expose the token.
  #
  # - Set both env vars in a shell startup file. The benefit of this approach
  #   is that the token can be loaded dynamically from a secure store, e.g.,
  #   from the macOS keychain. The downside is that the token is only visible
  #   to Claude on the CLI, not in the VSCode extension. VSCode generally
  #   doesn't have access to the shell env (unless it was launched via `code`
  #   from the terminal).
  #
  # - A hybrid approach is to set CLAUDE_CODE_USE_BEDROCK in
  #   `~/.claude/settings.json` and set AWS_BEARER_TOKEN_BEDROCK dynamically
  #   in a shell startup file. It's not entirely clear why this setup works,
  #   but it allows Claude to be used both on the CLI and in the VSCode
  #   extension without exposing the token in the settings file.
  #
  # The hybrid approach is taken here.

  # Installed as a plain package rather than via `programs.claude-code`, so
  # that Home Manager never takes ownership of any files under `~/.claude`.
  # (Note that the version is pinned by nixpkgs; Claude Code can't update
  # itself.)
  home.packages = [ pkgs.claude-code ];

  programs.zsh.envExtra = ''
    export AWS_BEARER_TOKEN_BEDROCK="$(security find-generic-password -a claude -s claude -w 2>/dev/null || true)"
    export AWS_REGION=us-east-1
  '';
}
