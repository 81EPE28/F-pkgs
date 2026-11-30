{
  mkTccPkg,
  fetchgit,
}:
mkTccPkg {
  pname = "samurai";
  version = "1.3-unstable-2026";
  src = fetchgit {
    url = "https://github.com/michaelforney/samurai.git";
    rev = "b37524dbb762adfd140e5c306fc4b1aa258971bf";
    hash = "sha256-dBRshHereMM1s63zsWZPFATXCDXV5VG5eq4hoQayMLY=";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
