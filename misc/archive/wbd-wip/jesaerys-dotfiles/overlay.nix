# Custom packages for all machines. Each package lives in ./pkgs/<name>/ as a
# plain `callPackage`-style file; this overlay is the only place they're wired
# into nixpkgs.
final: prev: {
  nix-impure-env = final.callPackage ./pkgs/nix-impure-env/package.nix { };
}
