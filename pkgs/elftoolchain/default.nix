{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "elftoolchain";
  version = "f7e9afc6f9ad0d84ea73b4659c5d6d13275d2306";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/openbsd/headers
  extraEnv = {
    OASIS_CFLAGS = "-Wall -Wpedantic";
  } // extraEnv;
}
