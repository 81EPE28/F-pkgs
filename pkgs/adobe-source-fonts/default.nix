{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "adobe-source-fonts";
  version = "2.038R-ro/1.058R-it/1.018R-var";
  inherit src patches buildScript;
  extraEnv = {
  } // extraEnv;
}
