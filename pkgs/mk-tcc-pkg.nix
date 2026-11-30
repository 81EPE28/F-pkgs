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
  extraMakeFlags ? [ ],
}:
stdenvNoCC.mkDerivation {
  inherit pname version src;

  nativeBuildInputs = [ gnumake ];

  buildPhase = ''
    mkdir -p "$TMPDIR/bin"
    cat <<WRAP > "$TMPDIR/bin/tcc-static"
#!/bin/sh
exec "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "\$@"
WRAP
    chmod +x "$TMPDIR/bin/tcc-static"
    make \
      CC="$TMPDIR/bin/tcc-static" \
      LD="$TMPDIR/bin/tcc-static" \
      AR="${tinyccCompiler}/bin/tcc -ar" \
      RANLIB=true \
      CFLAGS="-std=c99 -Wall -pedantic -Os" \
      LDFLAGS="-static -B${tinyccLibs}/lib -L${bootMusl}/lib" \
      ${builtins.concatStringsSep " " extraMakeFlags}
  '';

  installPhase = ''
    make PREFIX="$out" install
  '';
}
