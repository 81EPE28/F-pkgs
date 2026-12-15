{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "libjpeg-turbo";
  version = "10ba6ed3365615ed5c2995fe2d240cb2d5000173";
  inherit src patches buildScript;
  extraEnv = {
  } // extraEnv;
}
