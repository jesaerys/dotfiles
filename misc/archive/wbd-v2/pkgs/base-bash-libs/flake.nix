{
  description = "Reusable Bash libraries extracted from Base";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        pname = "base-bash-libs";
        version = "1.2.0";
        owner = "basefoundry";

        base-bash-libs = pkgs.stdenvNoCC.mkDerivation ({
          inherit pname version;
          meta = {
            description = "Reusable Bash libraries extracted from Base";
            longDescription = ''
              Usage is basically the same as described in the `base-bash-libs`
              readme:

              - Sourcing the stdlib directly (in this case, from the nix store
                instead of from homebrew's package tree):

                ```bash
                #!/usr/bin/env bash
                base_bash_libs_prefix="$(nix-store --query "$(command -v base-bash)")"
                source "$base_bash_libs_prefix/libexec/lib/bash/std/lib_std.sh"
                import "$base_bash_libs_prefix/libexec/lib/bash/str/lib_str.sh"
                # etc.
                ```

              - Using the standalone `base-bash` launcher:

                ```bash
                #!/usr/bin/env base-bash
                import_base_bash_lib str/lib_str.sh
                # etc.
                ```

              Also, in-line scripts in Nix can refer to the derivation:

              ```nix
              text = '''
                source "''${base-bash-libs}/libexec/lib/bash/std/lib_std.sh"
                source "''${base-bash-libs}/libexec/lib/bash/str/lib_str.sh"
                # etc.
              '''
              ```
            '';
            homepage = "https://github.com/${owner}/${pname}";
            license = pkgs.lib.licenses.asl20;
            platforms = pkgs.lib.platforms.all;
          };

          src = pkgs.fetchFromGitHub {
            inherit owner;
            repo = pname;
            tag = "v${version}";
            hash = "sha256-I6OFkhu6k7guUD+zVypvLUxmwh6ruo5U7ZS0iWLRP+s=";
          };

          buildInputs = [
            pkgs.bash
            pkgs.coreutils
          ];

          dontBuild = true;

          # Inspired by the homebrew formula
          # https://github.com/basefoundry/homebrew-base/blob/main/Formula/base-bash-libs.rb
          installPhase = ''
            runHook preInstall

            mkdir -p "$out/bin"
            cp bin/base-bash "$out/bin/"

            mkdir -p "$out/libexec"
            cp -r lib "$out/libexec/"
            cp VERSION "$out/libexec/"

            mkdir -p "$out/share/base-bash-libs"
            cp README.md CHANGELOG.md LICENSE NOTICE "$out/share/base-bash-libs/"
            cp -r examples "$out/share/base-bash-libs/"

            runHook postInstall
          '';
        });
      in
      {
        packages.default = base-bash-libs;
      }
    );
}
