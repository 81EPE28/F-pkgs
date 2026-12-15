{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "x509cert";
  version = "f25cb85dc71dce619c3fbb9e4aa28e3e9beba1ff";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/bearssl/headers
  extraEnv = {
    OASIS_CFLAGS = "-std=c99 -Wall -Wpedantic";
  } // extraEnv;
}
