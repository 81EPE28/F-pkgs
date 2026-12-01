{ mkTccPkg }:
mkTccPkg {
  pname = "mrsh";
  version = "2021-01-10";
  src = builtins.fetchurl {
    url = "https://github.com/emersion/mrsh/archive/9f9884083831ea1f94bdda5151c5df3888932849.tar.gz";
    sha256 = "05bgya8ggvkspsp0h7c7v4p0cg9i3zacbrgvd4z7l0clcxvax2jw";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
