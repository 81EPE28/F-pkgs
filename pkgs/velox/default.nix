{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "velox";
  version = "2ae5e99dfcccfc10f98b3e1a697201db4a8676f8";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/fontconfig/headers pkg/libinput/headers pkg/libxkbcommon/headers pkg/linux-headers/headers pkg/pixman/headers pkg/swc/headers pkg/wayland/headers pkg/wld/headers
  extraEnv = {
  } // extraEnv;
}
