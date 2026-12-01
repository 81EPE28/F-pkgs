{
  stdenvNoCC,
  gnumake,
  tinyccCompiler,
  tinyccLibs,
  bootMusl,
}:
{
  pname,
  version,
  src,
  static ? true,
  extraMakeFlags ? [ ],
}:
let
  linkFlag = if static then "-static " else "";
in
stdenvNoCC.mkDerivation {
  inherit pname version src;

  nativeBuildInputs = [ gnumake ];

  buildPhase = ''
    mkdir -p "$TMPDIR/bin"
    cat <<WRAP > "$TMPDIR/bin/tcc-cc"
#!/bin/sh
exec "${tinyccCompiler}/bin/tcc" ${linkFlag}-B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "\$@"
WRAP
    chmod +x "$TMPDIR/bin/tcc-cc"
    make \
      CC="$TMPDIR/bin/tcc-cc" \
      LD="$TMPDIR/bin/tcc-cc" \
      AR="${tinyccCompiler}/bin/tcc -ar" \
      RANLIB=true \
      CFLAGS="-std=c99 -Wall -pedantic -Os" \
      LDFLAGS="${linkFlag}-B${tinyccLibs}/lib -L${bootMusl}/lib" \
      ${builtins.concatStringsSep " " extraMakeFlags}
  '';

  installPhase = ''
    make PREFIX="$out" install
  '';
}
