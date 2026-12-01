{ mkTccPkg }:
mkTccPkg {
  pname = "qbe";
  version = "1.2-unstable-2026";
  src = builtins.fetchGit {
    url = "git://c9x.me/qbe.git";
    rev = "HEAD";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
