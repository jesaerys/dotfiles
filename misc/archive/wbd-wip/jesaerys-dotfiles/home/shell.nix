{ ... }:
{
  home.shellAliases = {
    ll = "ls -lF";
  };

  # zsh is the default on macos:
  programs.zsh = {
    enable = true;

    initContent = ''
      export PS1="%B%F{blue}%1~ %% %f%b"
      export PS2="%B%F{blue}> %f%b"

      [[ -r "''${ZDOTDIR:-$HOME}/.zshrc.local" ]] && source "''${ZDOTDIR:-$HOME}/.zshrc.local"
    '';

    # Home Manager emits SHARE_HISTORY by default; turn that off at the source
    # rather than relying on NO_SHARE_HISTORY below coming later in the
    # generated `setopt` line (which depends on module order).
    history.share = false;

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
}
