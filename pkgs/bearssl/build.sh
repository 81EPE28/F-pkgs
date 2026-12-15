#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs" "$out/lib" "$out/include"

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
  if [ -d "$d" ] && [ -d "$d/src" ] && [ -d "$d/inc" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

base_cflags="-Iinc -Isrc ${OASIS_CFLAGS:-} ${CFLAGS:-}"
objs=""
for f in $(find src -name '*.c' | sort); do
  obj="$work/objs/${f%.c}.o"
  mkdir -p "$(dirname "$obj")"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$out/lib/libbearssl.a" $objs
cp -R inc/. "$out/include/"
