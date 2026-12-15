{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "skeleton";
  version = "0-unstable";
  inherit src patches buildScript;
  extraEnv = {
  } // extraEnv;
}
