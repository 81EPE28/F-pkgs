#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs" "$out/lib"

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
  if [ -d "$d" ] && [ -f "$d/lpvm.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

inc_flags=""
[ -n "${LUA_INC:-}" ] && inc_flags="$inc_flags -I$LUA_INC"
base_cflags="-I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"

srcs="lpvm.c lpcap.c lptree.c lpcode.c lpprint.c lpcset.c"
objs=""
for f in $srcs; do
  obj="$work/objs/${f%.c}.o"
  mkdir -p "$(dirname "$obj")"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$out/lib/liblpeg.a" $objs
