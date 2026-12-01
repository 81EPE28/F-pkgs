{ mkTccPkg }:
mkTccPkg {
  pname = "samurai";
  version = "1.3-unstable-2026";
  src = builtins.fetchGit {
    url = "https://github.com/michaelforney/samurai.git";
    rev = "b37524dbb762adfd140e5c306fc4b1aa258971bf";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
