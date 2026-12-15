{
  system ? builtins.currentSystem,
  mkPkgArgs ? { },
  perpSrc,
  perpPatches ? [ ],
  blake3Src,
}:
let
  mkPkg = import ./pkgs/mk-pkg.nix ({ inherit system; } // mkPkgArgs);
in {
  inherit mkPkg;

  perp = mkPkg {
    pname = "perp";
    version = "2.07";
    src = perpSrc;
    patches = perpPatches;
    buildScript = ./pkgs/perp/build.sh;
  };

  blake3-c = mkPkg {
    pname = "blake3-c";
    version = "1.8.2";
    src = blake3Src;
    buildScript = ./pkgs/blake3-c/build.sh;
  };
}
