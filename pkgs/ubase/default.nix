{
  mkPkg,
  ubaseSrc,
  mkPkgArgs ? { },
}:
mkPkg (
  {
    pname = "ubase";
    version = "unstable";
    src = ubaseSrc;
    buildScript = ./build.sh;
  }
  // mkPkgArgs
)
