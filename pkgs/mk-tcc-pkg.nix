{
  tinyccCompiler,
  tinyccLibs,
  bootMusl,
  buildTools ? [ ],
  system ? "x86_64-linux",
  builderBin ? "/bin/sh",
}:
{
  pname,
  version,
  src,
  static ? true,
  makeCmd ? "make",
  configureCmd ? null,
  extraMakeFlags ? [ ],
}:
let
  linkFlag = if static then "-static " else "";
  toolBinPaths = map (t: "${t}/bin") ([ tinyccCompiler bootMusl ] ++ buildTools);
in
builtins.derivation {
  name = "${pname}-${version}";
  inherit system src;
  builder = builderBin;
  args = [
    "-c"
    ''
      set -e
      export PATH="$PWD/work/bin:${builtins.concatStringsSep ":" toolBinPaths}"
      work="$PWD/work"
      mkdir -p "$work/bin" "$work/src" "$out"
      ln -sf /bin/sh "$work/bin/sh"
      cat <<WRAP > "$work/bin/cc"
#!/bin/sh
exec "${tinyccCompiler}/bin/tcc" ${linkFlag}-B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "\$@"
WRAP
      chmod +x "$work/bin/cc"
      export CC="$work/bin/cc"
      export LD="$work/bin/cc"
      export AR="${tinyccCompiler}/bin/tcc -ar"
      export RANLIB=true
      export SHELL=/bin/sh
      if [ -d "$src" ]; then
        cp -r "$src"/. "$work/src/"
      else
        case "$src" in
          *.tar.gz|*.tgz) gzip -dc "$src" | tar -xf - -C "$work/src" ;;
          *.tar.bz2|*.tbz2) bzip2 -dc "$src" | tar -xf - -C "$work/src" ;;
          *.tar.xz|*.txz) xz -dc "$src" | tar -xf - -C "$work/src" ;;
          *.tar) tar -xf "$src" -C "$work/src" ;;
          *) cp "$src" "$work/src/" ;;
        esac
        for d in "$work/src"/*; do
          if [ -d "$d" ]; then
            mv "$d"/* "$work/src/" 2>/dev/null || true
          fi
        done
      fi
      chmod -R u+w "$work"
      cd "$work/src"
      ${if configureCmd == null then "" else configureCmd}
      ${makeCmd} SHELL=/bin/sh CC="$CC" LD="$LD" AR="$AR" RANLIB="$RANLIB" CFLAGS="-std=c99 -Os" LDFLAGS="${linkFlag}-B${tinyccLibs}/lib -L${bootMusl}/lib" ${builtins.concatStringsSep " " extraMakeFlags}
      ${makeCmd} SHELL=/bin/sh PREFIX="$out" install
    ''
  ];
}
