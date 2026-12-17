{
  mkPkg,
  sbaseSrc,
  mkPkgArgs ? { },
}:
mkPkg (
  {
    pname = "sbase";
    version = "unstable";
    src = sbaseSrc;
    buildScript = ./build.sh;
  }
  // mkPkgArgs
)
