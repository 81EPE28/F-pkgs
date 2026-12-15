#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs" "$out/bin"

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
  if [ -d "$d" ] && [ -f "$d/wl9.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

inc_flags=""
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

lib_flags=""
for d in ${DEPS_LIB:-}; do
  lib_flags="$lib_flags -L$d"
done

base_cflags="-std=c11 -Wall -Wpedantic -Wno-parentheses -I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:--lwayland-server}"

srcs="wl9.c c9.c fs.c util.c keymap.c server-decoration-protocol.c"

objs=""
for f in $srcs; do
  if [ -f "$f" ]; then
    obj="$work/objs/${f%.c}.o"
    mkdir -p "$(dirname "$obj")"
    $CC $base_cflags -c "$f" -o "$obj"
    objs="$objs $obj"
  fi
done

for extra in ${EXTRA_OBJS:-}; do
  [ -n "$extra" ] && objs="$objs $extra"
done

if [ -n "$objs" ]; then
  $CC $base_cflags $objs $base_ldflags $libs -o "$out/bin/wl9"
  chmod 755 "$out/bin/wl9"
fi
