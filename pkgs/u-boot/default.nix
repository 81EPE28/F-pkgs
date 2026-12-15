{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "u-boot";
  version = "2021.04";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/linux-headers/headers
  extraEnv = {
    OASIS_CFLAGS = "-D USE_HOSTCC";
  } // extraEnv;
}
