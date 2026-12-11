{
  description = "F-pkgs: minimal packages built with tinycc-musl and musl";

  outputs =
    { self }:
    let
      lon = import ./lon.nix;
      pkgsBySystem = system: import lon.nixpkgs { inherit system; };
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
          default = fp.dash;
          inherit (fp) sbase ubase qbe cproc samurai sdhcp tccCompiler tccLibs bootMusl;
        }
      );
    };
}
