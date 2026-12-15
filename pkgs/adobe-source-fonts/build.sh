#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"

work="$PWD/work"
mkdir -p "$work/src" "$out/share/fonts"

case "$src" in
  *.tar.gz|*.tgz) gzip -dc "$src" | tar -xf - -C "$work/src" ;;
  *.tar.xz) xz -dc "$src" | tar -xf - -C "$work/src" ;;
  *.tar) tar -xf "$src" -C "$work/src" ;;
  *)
    if [ -d "$src" ]; then
      cp -R "$src/." "$work/src/"
    else
      cp "$src" "$work/src/"
    fi
    ;;
esac

top="$work/src"
for d in "$work/src"/*; do
  if [ -d "$d" ] && [ -d "$d/OTF" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

fonts="
  SourceCodePro-Black SourceCodePro-BlackIt SourceCodePro-Bold SourceCodePro-BoldIt
  SourceCodePro-ExtraLight SourceCodePro-ExtraLightIt SourceCodePro-It SourceCodePro-Light
  SourceCodePro-LightIt SourceCodePro-Medium SourceCodePro-MediumIt SourceCodePro-Regular
  SourceCodePro-Semibold SourceCodePro-SemiboldIt
  SourceSans3-Black SourceSans3-BlackIt SourceSans3-Bold SourceSans3-BoldIt
  SourceSans3-ExtraLight SourceSans3-ExtraLightIt SourceSans3-It SourceSans3-Light
  SourceSans3-LightIt SourceSans3-Regular SourceSans3-Semibold SourceSans3-SemiboldIt
  SourceSerif4-Black SourceSerif4-BlackIt SourceSerif4-Bold SourceSerif4-BoldIt
  SourceSerif4-ExtraLight SourceSerif4-ExtraLightIt SourceSerif4-It SourceSerif4-Light
  SourceSerif4-LightIt SourceSerif4-Regular SourceSerif4-Semibold SourceSerif4-SemiboldIt
"

for font in $fonts; do
  if [ -f "OTF/${font}.otf" ]; then
    cp "OTF/${font}.otf" "$out/share/fonts/${font}.otf"
  fi
done
