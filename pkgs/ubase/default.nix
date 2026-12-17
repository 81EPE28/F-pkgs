{
  mkPkg,
  ubaseSrc,
  ubasePatches ? [ ],
}:
mkPkg {
  pname = "ubase";
  version = "unstable";
  src = ubaseSrc;
  patches = ubasePatches;
  buildScript = ./build.sh;
}
