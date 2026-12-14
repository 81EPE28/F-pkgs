{
  description = "F-pkgs: minimal packages built with tinycc-musl and musl";

  outputs =
    { self }:
    let
      pkgsBySystem = system: import (import ./nix/tamal { inherit system; }).nixpkgs { inherit system; };
      fPkgsFor = system: import ./default.nix {
        inherit system;
        pkgs = pkgsBySystem system;
      };
      forAllSystems = f: builtins.listToAttrs (map (system: {
        name = system;
        value = f system;
      }) [ "x86_64-linux" "aarch64-linux" ]);
    in
    {
      packages = forAllSystems (system:
        let fp = fPkgsFor system; in {
          default = fp.sbase;
          inherit (fp) sbase sdhcp perp sinit tccCompiler tccLibs bootMusl;
          inherit (fp) sbase sdhcp perp tccCompiler tccLibs bootMusl;
        }
      );
    };
}
