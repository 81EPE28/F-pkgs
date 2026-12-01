{ mkTccPkg }:
mkTccPkg {
  pname = "mrsh";
  version = "2021-01-10";
  src = builtins.fetchGit {
    url = "https://github.com/emersion/mrsh.git";
    rev = "9f9884083831ea1f94bdda5151c5df3888932849";
  };
  configureCmd = ''./configure --prefix="$out"'';
  extraMakeFlags = [ "PREFIX=$out" ];
}
