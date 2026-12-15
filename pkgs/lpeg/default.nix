{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "lpeg";
  version = "1.1.0";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/lua/headers
  extraEnv = {
    OASIS_CFLAGS = "-std=c99 -Wall -Wpedantic -D NDEBUG";
  } // extraEnv;
}
