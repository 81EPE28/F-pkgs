{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "hotplugd";
  version = "c15eea9bdeb974f828b6eda37f5f24a2420bd7e1";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/linux-headers/headers
  extraEnv = {
    OASIS_CFLAGS = "-std=c11 -Wall -Wextra -Wpedantic";
  } // extraEnv;
}
