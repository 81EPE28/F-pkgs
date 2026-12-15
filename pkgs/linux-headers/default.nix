{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "linux-headers";
  version = "7.0";
  inherit src patches buildScript;
  extraEnv = {
  } // extraEnv;
}
