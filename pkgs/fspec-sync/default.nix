{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "fspec-sync";
  version = "a79592936c865e001ac3003dddc5f60f0bada97e";
  inherit src patches buildScript;
  extraEnv = {
    OASIS_CFLAGS = "-std=c99 -Wall -Wpedantic -Wno-maybe-uninitialized";
  } // extraEnv;
}
