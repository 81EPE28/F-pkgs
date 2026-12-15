{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "dnssec-rr";
  version = "1c9796ac0b00d786a86dfcb4bd3f5e310e75b324";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/bearssl/headers
  extraEnv = {
    OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -D _POSIX_C_SOURCE=200809L";
  } // extraEnv;
}
