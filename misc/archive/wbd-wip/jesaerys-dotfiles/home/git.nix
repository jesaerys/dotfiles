{ lib, ... }:
let
  general = {
    programs.git = {
      enable = true;
      settings = {
        # Use vscode as the editor for git:
        core.editor = "code --wait";
      };
    };

    home.shellAliases = {
      git-as-jesaerys = ''
        git config set --local user.name jesaerys
        git config set --local user.email simonj0@icloud.com
      '';
    };
  };

  auth = {
    # The following sets up the credential helpers, in order:
    #
    # - `osxkeychain`: Allows git to look up credentials in the macOS
    #   keychain. If a suitable token isn't found, then git will try the next
    #   helper. Comes with git on macOS and it is automatically configured
    #   when `programs.git` is enabled.
    #
    # - `git-credential-oauth`: Used by git to generate OAuth tokens for
    #   remotes such as GitHub. git provides these tokens to the other
    #   helpers, such as `osxkeychain`, which will store them in the keychain.
    #   for future use.
    #
    # Use `git config get --all --show-origin credential.helper` to inspect
    # the resulting configuration.
    #
    # Finally, a default username is set for github.com so that git can
    # uniquely store and retrieve credentials for that host when a username
    # isn't included in the remote URL. (Though a username configured for a
    # more specific pattern, e.g., "http://github.com/some-org/", would take
    # precedence.)
    programs.git = {
      settings = {
        # Make jesaerys the default username for remote URLs on github.com:
        credential = {
          "https://github.com".username = "jesaerys";
        };
      };
    };
    programs.git-credential-oauth.enable = true;

    # A compelling option for authentication is `gh`, which is normally able
    # to insert itself as a credential helper in `~/.config/git/config` (this
    # happens when answering "yes" to "Authenticate Git with your GitHub
    # credentials?" during `gh auth login`). home-manager supports this same
    # integration when `programs.gh` is enabled, resulting in a
    # `~/.config/git/config` that looks like,
    #
    # ```
    # [credential "https://gist.github.com"]
    #         helper = ""
    #         helper = "/nix/store/...-gh-2.96.0/bin/gh auth git-credential"
    # 
    # [credential "https://github.com"]
    #         helper = ""
    #         helper = "/nix/store/...-gh-2.96.0/bin/gh auth git-credential"
    # ```
    #
    # Like any other program, enabling `programs.gh` tells home-manager to
    # take control of `gh`'s configuration. Unfortunately, `gh` expects to be
    # able to write to its config, causing things like `gh auth login` to fail
    # with a permission error (there's an open issue for this from 2022
    # https://github.com/nix-community/home-manager/issues/3401).
    #
    # It's still possible to use `gh` for authentication: add `gh` to
    # `home.packages` and add `gh auth git-credential` as a credential helper
    # in the git config. `gh` is not able to add itself automatically with
    # this setup, even when answering "yes" to "Authenticate Git with your
    # GitHub credentials?" during `gh auth login`. What that question *does*
    # seem to do is run `git credential approve` after acquiring a token,
    # which sends the token to the other helpers. One of the helpers is
    # `osxkeychain`, so the token gets stored in the keychain. If the answer
    # is "no", then that doesn't happen. No harm is done by answering "yes";
    # the effect is just like if `git-credential-oauth` were run.
    #
    # In the end, I'll just stick with the `osxkeychain`+`oauth` setup because
    # it's more general and less confusing.
  };
in
lib.mkMerge [
  general
  auth
]
