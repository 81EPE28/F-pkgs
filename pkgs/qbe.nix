{ mkTccPkg }:
mkTccPkg {
  pname = "qbe";
  version = "1.2-unstable-2026";
  src = builtins.fetchGit {
    url = "git://c9x.me/qbe.git";
    rev = "180d2eb4157b706dc480bce50ff6d03a65ec334b";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
