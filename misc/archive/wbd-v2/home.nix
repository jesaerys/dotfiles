{ lib, pkgs, mypkgs, ... }:
let
  meta = {
    home.stateVersion = "26.11";
    home.username = "jsimones";
    home.homeDirectory = "/Users/jsimones";
  };

  home-manager = {
    programs.home-manager.enable = true;
    news.display = "silent";
  };

  nix = {
    nix = {
      # Standalone home-manager needs an explicit package to generate the
      # per-user nix.conf; nix-darwin provided this default when home-manager
      # was embedded in the system config.
      package = pkgs.nix;

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
          "configurable-impure-env"
        ];
        # Cancel any prompt customizations from Nix; use startup file instead:
        bash-prompt-prefix = "";
        bash-prompt = "";
        bash-prompt-suffix = "";
      };
      extraOptions = ''
        !include nix.custom.conf
      '';
    };
  };

  home = {
    home.packages = [
      mypkgs.base-bash-libs
      mypkgs.nix-impure-env
      pkgs.nixfmt
      pkgs.shellcheck
    ];

    xdg = {
      enable = true;
      localBinInPath = true;
    };
  };

  shell = {
    home.shellAliases = {
      ll = "ls -lF";
    };

    # zsh is the default on macos:
    programs.zsh = {
      enable = true;

      initContent = ''
        export PS1="%B%F{blue}%1~ %% %f%b"
        export PS2="%B%F{blue}> %f%b"

        [[ -r "${ZDOTDIR:-$HOME}/.zshrc.local" ]] && source "${ZDOTDIR:-$HOME}/.zshrc.local"
      '';

      setOptions = [
        "INTERACTIVE_COMMENTS"

        # Don't let live sessions share history in real time, but still have
        # every session incrementally append to the same history file. Use
        # `fc -R` to read the latest history:
        "NO_SHARE_HISTORY"
        "INC_APPEND_HISTORY"
      ];
    };

    # nix shells use bash:
    programs.bash = {
      enable = true;

      initExtra = ''
        __set_prompt_style() {
          if [[ -n "$IN_NIX_SHELL" ]]; then
            printf "\001\e[1;32m\002"  # Bold + green
          else
            printf "\001\e[1;34m\002"  # Bold + blue
          fi
        }
        export PS1='$(__set_prompt_style)\W $ \[\e[0m\]'
        export PS2='$(__set_prompt_style)> \[\e[0m\]'

        [[ -r "$HOME/.bashrc.local" ]] && source "$HOME/.bashrc.local"
      '';
    };
  };

  git = {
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
  };

  direnv = {
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  wbd-home = {
    home.packages = [
      pkgs.acli
      pkgs.awscli2
      pkgs.gh
      pkgs.gimme-aws-creds
      pkgs.kind
      pkgs.docker-sbx # (Docker Desktop not installed via home-manager)
    ];
  };

  wbd-git = {
    programs.git = {
      settings = {
        # Make jacobsimones the default username for remote URLs in the
        # discovery-digital org:
        credential = {
          "https://github.com/discovery-digital".username = "jacobsimones";
          "https://github.com/jacobsimones".username = "jacobsimones";
        };
      };
    };

    home.shellAliases = {
      git-as-jacobsimones = ''
        git config set --local user.name jacobsimones
        git config set --local user.email jacobsimones@wbdcontractor.com
      '';
    };
  };

  wbd-okta = {
    # NOTE: This came from the wizard, `gimme-aws-creds --action-configure`.
    # - `aws_rolename = all` refreshes credentials for all roles at once.
    #   Leave it blank to select a role interactively.
    # - `cred_profile = acc-role` builds the AWS profile name from the account
    #   and role name (`acc` uses just the account, and `role` uses just the
    #   role name). Some roles have the same name across different accounts, so
    #   using `acc-role` is best.
    # - `resolve_aws_alias = False` causes the AWS profile name to include the
    #   account ID instead of the account's alias.
    # - `include_path = False` prevents the AWS profile name from including the
    #   full path to the role (e.g., `/role/subrole` instead of just `subrole`).
    #   Our role names aren't structured as paths, so `False` is fine.
    # - `force_classic = False` is required, otherwise Okta will try to use the
    #   classic flow.
    # - Other fields containing information provided to the wizard:
    #   `okta_org_url`, `client_id`, `gimme_creds_server`, `app_url`,
    #   `write_aws_creds`, `aws_default_duration`, `open_browser`
    # - The remaining fields were added by the wizard but don't seem to do
    #   anything for this setup.
    #
    # It's more natural to set this up as a composition where
    # `DEFAULT -> dsc -> base` and `warner -> base`, but that leads to a weird
    # recursion error (https://github.com/Nike-Inc/gimme-aws-creds/issues/227;
    # open since 2020). So, using inheritance+overrides instead:
    home.file.".okta_aws_login_config".text = ''
      [DEFAULT]
      okta_org_url = https://sso.example.com
      okta_auth_server = 
      client_id = 0oa00000000000000000
      gimme_creds_server = appurl
      aws_appname = 
      aws_rolename = all
      write_aws_creds = True
      cred_profile = acc-role
      okta_username = 
      app_url = https://sso.example.com/home/amazon_aws/0oa00000000000000001/272
      resolve_aws_alias = False
      include_path = False
      preferred_mfa_type = 
      remember_device = n
      aws_default_duration = 36000
      output_format = 
      force_classic = False
      open_browser = True
      enable_keychain = y

      [dsc]
      inherits = DEFAULT

      [warnermedia]
      inherits = DEFAULT
      okta_org_url = https://example.okta.com
      app_url = https://example.okta.com/home/amazon_aws/0oa00000000000000002/272
    '';
  };

  wbd-nix = {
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
  };

  wbd-claude = {
    # NOTE: re: authentication for Claude:
    #
    # The following config generates a `~/.claude/settings.json` file
    # instructing Claude to authenticate using AWS Bedrock. It also sets up the
    # shell to load the Bedrock bearer token from the macOS keychain.
    #
    # The config assumes that the WBD-issued token has been added to the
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

    programs.claude-code = {
      enable = true;
    #   settings = {
    #     theme = "auto";
    #     env = {
    #       "CLAUDE_CODE_USE_BEDROCK" = "1";
    #     };
    #     # Grants access without a prompt, doesn't automatically add to context:
    #     additionalDirectories = [
    #       "/Users/jsimones/github.com/jacobsimones/notes"
    #     ];
    #     extraKnownMarketplaces = {
    #       claude-plugins-official = {
    #         source = {
    #           source = "github";
    #           repo = "anthropics/claude-plugins-official";
    #         };
    #       };
    #     };
    #     enabledPlugins = {
    #       "rust-analyzer-lsp@claude-plugins-official" = true;
    #     };
    #   };
    };
    programs.zsh.envExtra = ''
      export AWS_BEARER_TOKEN_BEDROCK="$(security find-generic-password -a claude -s claude -w 2>/dev/null || true)"
      export AWS_REGION=us-east-1
    '';
  };

in
lib.mkMerge [
  meta
  home-manager
  nix
  home
  shell
  git.general
  git.auth
  direnv
  wbd-home
  wbd-git
  wbd-okta
  wbd-nix
  wbd-claude
]
