#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/the_silver_searcher}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs/src" "$out/bin" "$out/share/man/man1"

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
  if [ -d "$d" ] && [ -d "$d/src" ] && [ -f "$d/src/main.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

inc_flags=""
[ -d "$oasis_dir" ] && inc_flags="$inc_flags -I$oasis_dir"
[ -n "${PCRE_INC:-}" ] && inc_flags="$inc_flags -isystem $PCRE_INC"
[ -n "${ZLIB_INC:-}" ] && inc_flags="$inc_flags -isystem $ZLIB_INC"
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

lib_flags=""
[ -n "${PCRE_LIB:-}" ] && lib_flags="$lib_flags -L$PCRE_LIB"
[ -n "${ZLIB_LIB:-}" ] && lib_flags="$lib_flags -L$ZLIB_LIB"
for d in ${DEPS_LIB:-}; do
  lib_flags="$lib_flags -L$d"
done

base_cflags="-D _GNU_SOURCE -I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:--lpcre -lz}"

srcs="
  src/ignore.c src/log.c src/options.c src/print.c src/print_w32.c
  src/scandir.c src/search.c src/lang.c src/util.c src/decompress.c
  src/main.c
"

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
  $CC $base_cflags $objs $base_ldflags $libs -o "$out/bin/ag"
  chmod 755 "$out/bin/ag"
fi

if [ -f "doc/ag.1" ]; then
  cp "doc/ag.1" "$out/share/man/man1/ag.1"
fi
