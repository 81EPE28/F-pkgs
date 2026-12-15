{
  description = "F-pkgs: reproducible minimal-bootstrap packages for FishX";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/a349d4b3ce421fa2a68b233bf13609665ebf0884";
    f-bootstrap = {
      url = "git+file:///home/omen/Documents/Fshix/F-bootstrap?ref=main";
    };
    perp-src = {
      url = "http://b0llix.net/perp/distfiles/perp-2.07.tar.gz";
      flake = false;
    };
    blake3-c-src = {
      url = "https://github.com/BLAKE3-team/BLAKE3/archive/df610ddc3b93841ffc59a87e3da659a15910eb46.tar.gz";
      flake = false;
    };
    atinout-src = {
      url = "https://downloads.sourceforge.net/atinout/atinout-0.9.1.tar.gz";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      f-bootstrap,
      perp-src,
      blake3-c-src,
      atinout-src,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forSystems =
        f:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = f system;
          }) systems
        );
      mkForSystem =
        system: extraArgs:
        let
          boot = f-bootstrap.packages.${system};
        in
        import ./default.nix ({
          inherit system;
          mkPkgArgs = {
            cc = "${boot.tccCompiler}/bin/tcc";
            ar = "${boot.tccCompiler}/bin/tcc -ar";
            libcInc = "${boot.bootMusl}/include";
            libcLib = "${boot.bootMusl}/lib";
            tccLibDir = boot.tccLibs;
            extraPath = [
              "${boot.tccCompiler}/bin"
            ];
            static = true;
          };
          perpSrc = perp-src;
          blake3Src = blake3-c-src;
          atinoutSrc = atinout-src;
        } // extraArgs);
    in
    {
      lib.mkFPkgs = mkForSystem;

      packages = forSystems (
        system:
        let
          fp = mkForSystem system { };
          pkgs = import nixpkgs { inherit system; };
        in
        {
          inherit (fp) perp blake3-c atinout;
          default = pkgs.symlinkJoin {
            name = "f-pkgs-tcc";
            paths = [
              fp.perp
              fp.blake3-c
              fp.atinout
            ];
          };
        }
      );
    };
}
