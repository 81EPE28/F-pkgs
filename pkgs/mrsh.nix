{ mkTccPkg }:
mkTccPkg {
  pname = "mrsh";
  version = "2021-01-10";
  src = builtins.fetchurl {
    url = "https://github.com/emersion/mrsh/archive/9f9884083831ea1f94bdda5151c5df3888932849.tar.gz";
    sha256 = "0vvdwzw3fq74lwgmy6xxkk01sd68fzhsw84c750lm1dma22xhjci";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
