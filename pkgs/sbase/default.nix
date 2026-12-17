{
  mkPkg,
  sbaseSrc,
  sbasePatches ? [ ],
}:
mkPkg {
  pname = "sbase";
  version = "unstable";
  src = sbaseSrc;
  patches = sbasePatches;
  buildScript = ./build.sh;
}
