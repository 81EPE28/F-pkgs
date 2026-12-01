{ mkTccPkg }:
mkTccPkg {
  pname = "dash";
  version = "0.5.13.5";
  src = builtins.fetchurl {
    url = "http://gondor.apana.org.au/~herbert/dash/files/dash-0.5.13.5.tar.gz";
    sha256 = "0d230502422d2666b3879c4c2694f37025f6d13654451bf9ff3b9a13398c8513";
  };
  configureCmd = "./configure --prefix=\"$out\"";
  extraMakeFlags = [ "PREFIX=$out" ];
}
