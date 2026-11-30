{
  description = "F-pkgs: minimalist static musl package polyrepo for F-nix";

  outputs =
    { self }:
    let
      sources = import ./lon.nix;
      lib = import (sources.nixpkgs + "/lib");
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f (import sources.nixpkgs { inherit system; }));
    in
    {
      packages = forAllSystems (pkgs: import ./default.nix { inherit pkgs; });
    };
}
