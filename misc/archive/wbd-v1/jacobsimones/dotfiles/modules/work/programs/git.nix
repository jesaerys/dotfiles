{ ... }:

{
  programs.git = {
    settings = {
      # Make jacobsimones the default username for remote URLs in the
      # discovery-digital org:
      credential = {
        "https://github.com/discovery-digital".username = "jacobsimones";
      };
    };
  };

  # programs.ssh = {
  #   settings = {
  #     "github.com" = {
  #       IdentityFile = "~/.ssh/id_ed25519.jacobsimones";
  #       IdentitiesOnly = "yes"; 
  #     };
  #   };
  # };
}