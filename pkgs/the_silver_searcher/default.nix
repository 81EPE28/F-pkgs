{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "the_silver_searcher";
  version = "520ff29c528503668020c8cbedb5b03bccf4c7e0";
  inherit src patches buildScript;
  # Oasis pkg.deps in gen.lua: pkg/pcre/headers pkg/zlib/headers
  extraEnv = {
    OASIS_CFLAGS = "-D _GNU_SOURCE";
  } // extraEnv;
}
