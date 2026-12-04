{ ... }:
{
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
}
