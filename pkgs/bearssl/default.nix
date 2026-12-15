{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "bearssl";
  version = "7bea48e5e850ab4cafbe68d3765cdaba13a86d6f";
  inherit src patches buildScript;
  extraEnv = {
    OASIS_CFLAGS = "-Wall -D BR_RDRAND=0 -D BR_USE_GETENTROPY";
  } // extraEnv;
}
