{ mkTccPkg }:
mkTccPkg {
  pname = "cproc";
  version = "0-unstable-2026";
  src = builtins.fetchGit {
    url = "https://github.com/michaelforney/cproc.git";
    rev = "d1c53ddf56571573a7025324c8dd5c6d547a4d1f";
  };
  extraMakeFlags = [ "CFLAGS=\"-std=c99 -Os\"" ];
}
