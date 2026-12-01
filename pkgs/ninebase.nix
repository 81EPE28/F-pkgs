{ mkTccPkg }:
mkTccPkg {
  pname = "9base";
  version = "6";
  src = builtins.fetchTarball {
    url = "https://dl.suckless.org/tools/9base-6.tar.gz";
    sha256 = "1sbddlbp9ky55pm1ll0wyn5ia9g65p6q6r49q2931kxlnl74i5r9";
  };
  extraMakeFlags = [ "PREFIX=$out" "MANPREFIX=$out/share/man" ];
}
