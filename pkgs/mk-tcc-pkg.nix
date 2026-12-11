{
  tinyccCompiler,
  tinyccLibs,
  bootMusl,
  buildTools ? [ ],
  sbasePkg ? null,
  shPkg ? null,
  builderBin ? (if shPkg != null then "${shPkg}/bin/sh" else "/bin/sh"),
  system ? "x86_64-linux",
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
  baseBins = if sbasePkg != null then [ "${sbasePkg}/bin" ] else [ ];
  toolBinPaths = map (t: "${t}/bin") (baseBins ++ [ tinyccCompiler bootMusl ] ++ buildTools);
  shimDir = ./shims;
  tccBase = "${tinyccCompiler}/bin/tcc ${linkFlag}-B${tinyccLibs}/lib -I${bootMusl}/include -L${bootMusl}/lib";
in
builtins.derivation {
  name = "${pname}-${version}";
  inherit system src;
  builder = builderBin;
  args = [
    "-c"
    ''
      set -e
      work="$PWD/work"
      ${tccBase} "${shimDir}/mkdir.c" -o "$PWD/mkdir"
      "$PWD/mkdir" -p "$PWD/bootbin" "$work/src" "$out"
      ${tccBase} "${shimDir}/mv.c" -o "$PWD/bootbin/mv"
      "$PWD/bootbin/mv" "$PWD/mkdir" "$PWD/bootbin/mkdir"
      export PATH="$PWD/bootbin:${builtins.concatStringsSep ":" toolBinPaths}"
      mkdir -p "$work/bin"
      for s in mkdir mv cp chmod ln copy_tree find sed dirname cat; do
        ${tccBase} "${shimDir}/$s.c" -o "$work/bin/$s"
      done
      export PATH="$work/bin:${builtins.concatStringsSep ":" toolBinPaths}"
      cp "${builderBin}" "$work/bin/sh" && chmod 755 "$work/bin/sh"
      printf '%s\n' '#!/bin/sh' 'exec ${tccBase} "$@"' > "$work/bin/cc"
      printf '#!/bin/sh\nexit 0\n' > "$work/bin/ranlib"
      chmod 755 "$work/bin/cc" "$work/bin/ranlib"
      export CC="$work/bin/cc"
      export LD="$work/bin/cc"
      export AR="${tinyccCompiler}/bin/tcc -ar"
      export RANLIB=true
      export SHELL="${builderBin}"
      if [ -d "$src" ]; then
        "$work/bin/copy_tree" "$src" "$work/src"
      else
        case "$src" in
          *.tar.gz|*.tgz) gzip -dc "$src" | tar -xf - -C "$work/src" ;;
          *.tar.bz2|*.tbz2) bzip2 -dc "$src" | tar -xf - -C "$work/src" ;;
          *.tar.xz|*.txz) xz -dc "$src" | tar -xf - -C "$work/src" ;;
          *.tar) tar -xf "$src" -C "$work/src" ;;
          *) cp "$src" "$work/src/" ;;
        esac
        for d in "$work/src"/*; do
          [ -d "$d" ] && mv "$d"/* "$work/src/" 2>/dev/null || true
        done
      fi
      cd "$work/src"
      ${if configureCmd == null then "" else configureCmd}
      ${makeCmd} SHELL="${builderBin}" CC="$CC" LD="$LD" AR="$AR" RANLIB="$RANLIB" CFLAGS="-std=c99 -Os" LDFLAGS="${linkFlag}-B${tinyccLibs}/lib -L${bootMusl}/lib" ${builtins.concatStringsSep " " extraMakeFlags}
      ${makeCmd} SHELL="${builderBin}" PREFIX="$out" install
    ''
  ];
}
