{
  stdenvNoCC,
  fetchgit,
  gnumake,
  tinyccCompiler,
  tinyccLibs,
  bootMusl,
}:
stdenvNoCC.mkDerivation {
  pname = "cproc";
  version = "0-unstable-2026";
  src = fetchgit {
    url = "https://git.sr.ht/~mcf/cproc";
    rev = "d1c53ddf73d7c3f05e3a3e2c7a49506a2e0425a8";
    hash = "sha256-u9zlMI0NOLUXCXtEWw/c8gOgqeH6yAq+ZIqIoywPitU=";
  };
  nativeBuildInputs = [ gnumake ];
  configurePhase = ''
    mkdir -p "$TMPDIR/bin"
    cat <<WRAP > "$TMPDIR/bin/tcc-static"
#!/bin/sh
exec "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "\$@"
WRAP
    chmod +x "$TMPDIR/bin/tcc-static"
    if [ -x ./configure ]; then
      ./configure --prefix="$out" --host=x86_64-linux-musl || \
      ./configure --prefix="$out" x86_64-linux-musl || \
      ./configure x86_64-linux-musl || \
      (sh -n ./configure; ./configure --help || true)
    fi
  '';
  buildPhase = ''
    make \
      CC="$TMPDIR/bin/tcc-static" \
      LD="$TMPDIR/bin/tcc-static" \
      AR="${tinyccCompiler}/bin/tcc -ar" \
      RANLIB=true \
      CFLAGS="-std=c99 -Os" \
      LDFLAGS="-static -B${tinyccLibs}/lib -L${bootMusl}/lib"
  '';
  installPhase = ''
    make PREFIX="$out" install
  '';
}
