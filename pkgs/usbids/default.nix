{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "usbids";
  version = "075e753cd7d7784f597b998f97c056bbc3472f9b";
  inherit src patches buildScript;
  extraEnv = {
  } // extraEnv;
}
