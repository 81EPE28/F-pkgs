{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "pcre";
  version = "8.45";
  inherit src patches buildScript;
  extraEnv = {
    OASIS_CFLAGS = "-D HAVE_CONFIG_H";
  } // extraEnv;
}
