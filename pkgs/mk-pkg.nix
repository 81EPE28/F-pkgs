{
  system ? builtins.currentSystem,
  shBin ? "/bin/sh",
  cc ? "tcc",
  ar ? "tcc -ar",
  ld ? cc,
  make ? "make",
  libcInc ? null,
  libcLib ? null,
  extraPath ? [ ],
  gzipBin ? "gzip",
  static ? true,
}:
{
  pname,
  version,
  src,
  patches ? [ ],
  buildScript,
  extraEnv ? { },
}:
let
  incFlags = if libcInc == null then "" else "-I${libcInc}";
  libFlags = if libcLib == null then "" else "-L${libcLib}";
  linkFlags = if static then "-static" else "";
  pathStr = builtins.concatStringsSep ":" (extraPath ++ [ "/bin" "/usr/bin" ]);
in
builtins.derivation ({
  name = "${pname}-${version}";
  inherit system src;
  builder = shBin;
  PATH = pathStr;
  CC = cc;
  AR = ar;
  LD = ld;
  MAKE = make;
  CFLAGS = "-std=c99 -Os ${incFlags}";
  LDFLAGS = "${linkFlags} ${libFlags}";
  GZIP_BIN = gzipBin;
  PATCHES = builtins.concatStringsSep " " patches;
  BUILD_SCRIPT = buildScript;
  args = [ "-c" "set -eu; exec sh \"$BUILD_SCRIPT\"" ];
} // extraEnv)
