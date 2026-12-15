{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "libtls-bearssl";
  version = "9cf87946fb300fb0c534338cb8a6ad36741fe8fb";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/bearssl/headers
  extraEnv = {
    OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -D _DEFAULT_SOURCE -D LIBRESSL_INTERNAL";
  } // extraEnv;
}
