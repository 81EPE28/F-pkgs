{
  mkTccPkg,
  fetchgit,
}:
mkTccPkg {
  pname = "cproc";
  version = "0-unstable-2026";
  src = fetchgit {
    url = "https://git.sr.ht/~mcf/cproc";
    rev = "d1c53ddf73d7c3f05e3a3e2c7a49506a2e0425a8";
    hash = "sha256-u9zlMI0NOLUXCXtEWw/c8gOgqeH6yAq+ZIqIoywPitU=";
  };
  extraMakeFlags = [ "CFLAGS=\"-std=c99 -Os\"" ];
}
