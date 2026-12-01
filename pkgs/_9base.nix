{ mkTccPkg }:
mkTccPkg {
  pname = "9base";
  version = "6";
  src = builtins.fetchGit {
    url = "https://git.suckless.org/9base";
    rev = "63916da7bd6d73d9a405ce83fc4ca34845667cce";
  };
  extraMakeFlags = [
    "PREFIX=$out"
    "MANPREFIX=$out/share/man"
    "CFLAGS=\"-c -std=c99 -Os -I. -Ilib9 -Ilib9/sec -DPLAN9PORT\""
  ];
}
