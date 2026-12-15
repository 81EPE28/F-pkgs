{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "awk";
  version = "72e9b56caddb4a6f8d1405315a5183c26b8650a4";
  inherit src patches buildScript;
  extraEnv = {
    OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -D _XOPEN_SOURCE=700";
  } // extraEnv;
}
