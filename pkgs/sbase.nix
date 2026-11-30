{
  stdenvNoCC,
  fetchgit,
  gnumake,
  tinyccCompiler,
  tinyccLibs,
  bootMusl,
}:
stdenvNoCC.mkDerivation {
  pname = "sbase";
  version = "0-unstable-2025-09-19";

  src = fetchgit {
    url = "git://git.suckless.org/sbase";
    rev = "055cc1ae1b3a13c3d8f25af0a4a3316590efcd48";
    hash = "sha256-brL6NL3xv0ZrAO9hWJRr1wQy6//UzwoF0Hxreqzar50=";
  };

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
      LDFLAGS="-static -B${tinyccLibs}/lib -L${bootMusl}/lib"
  '';

  installPhase = ''
    make PREFIX="$out" install
  '';
}
