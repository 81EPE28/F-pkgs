{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "terminus-font";
  version = "4.49.1";
  inherit src patches buildScript;
  extraEnv = {
  } // extraEnv;
}
