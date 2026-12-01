{
  mkTccPkg,
  fetchurl,
}:
mkTccPkg {
  pname = "dash";
  version = "0.5.13.5";
  src = fetchurl {
    url = "http://gondor.apana.org.au/~herbert/dash/files/dash-0.5.13.5.tar.gz";
    hash = "sha256-QAkBAaKkkfE+kB09SOkEFPJmNGKLm//zX/VANjwien0=";
  };
  configureCmd = "./configure --prefix=\"$out\"";
  extraMakeFlags = [ "PREFIX=$out" ];
}
