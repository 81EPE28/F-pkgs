{
  stdenvNoCC ? null,
  make ? null,
  tinyccCompiler,
  tinyccLibs,
  bootMusl,
  system ? builtins.currentSystem,
  builderBin ? null,
}:
{
  pname,
  version,
  src,
  static ? true,
  makeCmd ? (if make != null then (if builtins.pathExists "${make}/bin/pdpmake" then "${make}/bin/pdpmake" else "${make}/bin/make") else "make"),
  configureCmd ? null,
  extraMakeFlags ? [ ],
}:
let
  linkFlag = if static then "-static " else "";
  setupWrapper = ''
    mkdir -p "$TMPDIR/bin"
    cat <<WRAP > "$TMPDIR/bin/tcc-cc"
#!/bin/sh
exec "${tinyccCompiler}/bin/tcc" ${linkFlag}-B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "\$@"
WRAP
    chmod +x "$TMPDIR/bin/tcc-cc"
    ln -sf "$TMPDIR/bin/tcc-cc" "$TMPDIR/bin/cc"
    export PATH="$TMPDIR/bin:$PATH"
    export CC="tcc-cc"
    export LD="tcc-cc"
  '';
  buildScript = ''
    ${setupWrapper}${if configureCmd == null then "" else configureCmd}
    ${makeCmd} \
      CC="$TMPDIR/bin/tcc-cc" \
      LD="$TMPDIR/bin/tcc-cc" \
      AR="${tinyccCompiler}/bin/tcc -ar" \
      RANLIB=true \
      CFLAGS="-std=c99 -Wall -pedantic -Os" \
      LDFLAGS="${linkFlag}-B${tinyccLibs}/lib -L${bootMusl}/lib" \
      ${builtins.concatStringsSep " " extraMakeFlags}
    ${makeCmd} PREFIX="$out" install
  '';
in
if builderBin != null then
  builtins.derivation {
    name = "${pname}-${version}";
    inherit system src;
    builder = builderBin;
    args = [
      "-c"
      ''
        TMPDIR="$(mktemp -d)"
        export TMPDIR
        ${if make != null then "export PATH=\"${make}/bin:\$PATH\"" else ""}
        mkdir -p "$TMPDIR/src"
        if [ -d "$src" ]; then
          cp -r "$src"/. "$TMPDIR/src/"
        else
          case "$src" in
            *.tar.gz|*.tgz) tar -xzf "$src" -C "$TMPDIR/src" --strip-components=1 ;;
            *.tar.xz|*.txz) tar -xJf "$src" -C "$TMPDIR/src" --strip-components=1 ;;
            *.tar.bz2|*.tbz2) tar -xjf "$src" -C "$TMPDIR/src" --strip-components=1 ;;
            *.tar) tar -xf "$src" -C "$TMPDIR/src" --strip-components=1 ;;
            *) cp "$src" "$TMPDIR/src/" ;;
          esac
        fi
        cd "$TMPDIR/src"
        ${buildScript}
      ''
    ];
  }
else
  stdenvNoCC.mkDerivation {
    inherit pname version src;

    nativeBuildInputs = if make != null then [ make ] else [ ];

    configurePhase = ''
      ${setupWrapper}${if configureCmd == null then "" else configureCmd}
    '';

    buildPhase = ''
      ${setupWrapper}
      ${makeCmd} \
        CC="$TMPDIR/bin/tcc-cc" \
        LD="$TMPDIR/bin/tcc-cc" \
        AR="${tinyccCompiler}/bin/tcc -ar" \
        RANLIB=true \
        CFLAGS="-std=c99 -Wall -pedantic -Os" \
        LDFLAGS="${linkFlag}-B${tinyccLibs}/lib -L${bootMusl}/lib" \
        ${builtins.concatStringsSep " " extraMakeFlags}
    '';

    installPhase = ''
      ${makeCmd} PREFIX="$out" install
    '';
  }
