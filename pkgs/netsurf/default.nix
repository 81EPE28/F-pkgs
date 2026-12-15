{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "netsurf";
  version = "738224c993623c36ac0e6d9548aa18c241a12e02";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/curl/headers pkg/freetype/headers pkg/libjpeg-turbo/headers pkg/libpng/headers pkg/libxkbcommon/headers pkg/linux-headers/headers pkg/pixman/headers pkg/utf8proc/headers pkg/wayland/headers pkg/wayland-protocols/headers pkg/zlib/headers
  extraEnv = {
    OASIS_CFLAGS = "-D NDEBUG";
  } // extraEnv;
}
