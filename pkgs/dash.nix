{ mkTccPkg }:
mkTccPkg {
  pname = "dash";
  version = "0.5.13.5";
  src = builtins.fetchurl {
    url = "http://gondor.apana.org.au/~herbert/dash/files/dash-0.5.13.5.tar.gz";
    sha256 = "0zbs48y3ch7mbzrzz6wbc8s6dwhl0kllhg8xj0zg34d4l80h22a0";
  };
  configureCmd = "./configure --prefix=\"$out\"";
  extraMakeFlags = [ "PREFIX=$out" ];
}
