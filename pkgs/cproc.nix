{ mkTccPkg }:
mkTccPkg {
  pname = "cproc";
  version = "0-unstable-2026";
  src = builtins.fetchGit {
    url = "https://git.sr.ht/~mcf/cproc";
    rev = "d1c53ddf73d7c3f05e3a3e2c7a49506a2e0425a8";
  };
  extraMakeFlags = [ "CFLAGS=\"-std=c99 -Os\"" ];
}
