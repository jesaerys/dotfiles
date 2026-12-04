final: prev: {
  # gimme-aws-creds is broken because okta>=3.0.0 breaks it. This is a known
  # issue with an (as yet unmerged) PR that pins okta to 2.9.latest:
  # - https://github.com/NixOS/nixpkgs/issues/494067
  # - https://github.com/NixOS/nixpkgs/pull/494062
  # This override applies the same fix. Once the PR lands in nixpkgs, delete it.
  gimme-aws-creds =
    let
      python = prev.python3.override {
        self = python;
        packageOverrides = _: pyprev: {
          okta = pyprev.okta.overridePythonAttrs (_: rec {
            version = "2.9.13";
            src = final.fetchPypi {
              pname = "okta";
              inherit version;
              hash = "sha256-jY6SZ1G3+NquF5TfLsGw6T9WO4smeBYT0gXLnRDoN+8=";
            };
          });
        };
      };
    in
    prev.gimme-aws-creds.override { python3 = python; };
}
