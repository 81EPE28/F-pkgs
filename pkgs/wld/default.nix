{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "wld";
  version = "3fe15e769cf81784215c003b18438184083af8ce";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/fontconfig/headers pkg/freetype/headers pkg/libdrm/headers pkg/linux-headers/headers pkg/pixman/headers pkg/wayland/headers
  extraEnv = {
    OASIS_CFLAGS = "-D WITH_WAYLAND_SHM -D WITH_WAYLAND_DRM -D WITH_DRM_INTEL -D WITH_DRM_NOUVEAU";
  } // extraEnv;
}
