# Generate a `~/.claude/settings.json` file and set up the shell to load the AWS
# Bedrock bearer token from the macOS keychain.
#
# To add the bearer token to the keychain, first copy it and then run the
# following:
# 
# ```sh
# security add-generic-password -a claude -s claude -w "$(pbpaste)"
# ```
#
# A bit of background:
#
# Discovery provides developers access to claude via bedrock with individual
# bearer tokens. This requires setting CLAUDE_CODE_USE_BEDROCK and storing the
# token in AWS_BEARER_TOKEN_BEDROCK. There are different ways to do this:
#
# - Set both CLAUDE_CODE_USE_BEDROCK and AWS_BEARER_TOKEN_BEDROCK in
#   `~/.claude/settings.json`. This works well in principle because claude will
#   read these settings regardless of how it's run (CLI or vscode extension).
#   Unfortunately, including those settings here in
#   `programs.claude-code.settings` would expose the token.
#
# - Set both env vars in a shell startup file. The benefit of this approach is
#   that the token can be loaded dynamically from a secure store, e.g., from the
#   macOS keychain. The downside is that the token is only visible to claude on
#   the CLI; the vscode extension generally doesn't have access to the shell env
#   (unless vscode was launched from the terminal with the `code` command).
#
# - A hybrid approach is to set CLAUDE_CODE_USE_BEDROCK in
#   `~/.claude/settings.json` and set AWS_BEARER_TOKEN_BEDROCK dynamically in a
#   shell startup file. It's not entirely clear why this setup works, but it
#   allows claude to be used both on the CLI and in the vscode extension without
#   exposing the token in the settings file.
#
# This file uses the hybrid approach.
#
{ pkgs, ... }:

{
  programs.claude-code = {
    enable = true;
    settings = {
      theme = "auto";
      env = {
        "CLAUDE_CODE_USE_BEDROCK" = "1";
      };
    };
  };
  programs.zsh.envExtra = pkgs.lib.mkOrder 1500 ''
    export AWS_BEARER_TOKEN_BEDROCK="$(security find-generic-password -a claude -s claude -w 2>/dev/null || true)"
    export AWS_REGION=us-east-1
  '';
}