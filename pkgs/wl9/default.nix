{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "wl9";
  version = "de70033524ef21dd01bde1d5d66a4679c8f34311";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/wayland/headers pkg/wayland-protocols/headers
  extraEnv = {
    OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -Wno-parentheses";
  } // extraEnv;
}
