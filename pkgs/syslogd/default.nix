{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "syslogd";
  version = "4f40184d8ada98fb61d821d1a1bcf9ebd68d1f66";
  inherit src patches buildScript;
  extraEnv = {
    OASIS_CFLAGS = "-std=c11 -Wall -Wextra -Wpedantic";
  } // extraEnv;
}
