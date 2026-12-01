{ mkTccPkg }:
mkTccPkg {
  pname = "9base";
  version = "6";
  src = builtins.fetchGit {
    url = "https://git.suckless.org/9base";
    rev = "50b6039c576e56e0c2501be7e9f160cb27bb7c5d";
  };
  extraMakeFlags = [ "PREFIX=$out" "MANPREFIX=$out/share/man" ];
}
