{ mkPkg, src, patches ? [ ], buildScript ? ./build.sh, extraEnv ? { } }:

mkPkg {
  pname = "netbsd-curses";
  version = "5b78297a1276a7d64c3be78d1e54251a1203a44a";
  inherit src patches buildScript;
  extraEnv = {
    OASIS_CFLAGS = "-Wall -Wpedantic -D _XOPEN_SOURCE=700 -D TERMINFO_DB";
  } // extraEnv;
}
