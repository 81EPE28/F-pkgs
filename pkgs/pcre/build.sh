#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

pkg_dir=$(cd "$(dirname "$BUILD_SCRIPT")" && pwd)
work="$PWD/work"
mkdir -p "$work/src" "$work/gen" "$work/objs" "$out/lib" "$out/include"

case "$src" in
  *.tar.gz|*.tgz) gzip -dc "$src" | tar -xf - -C "$work/src" ;;
  *.tar.bz2) bzip2 -dc "$src" | tar -xf - -C "$work/src" ;;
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
  if [ -d "$d" ] && [ -f "$d/pcre.h.in" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

cp "$pkg_dir/config.h" "$work/gen/config.h"
sed \
  -e 's,@PCRE_MAJOR@,8,' \
  -e 's,@PCRE_MINOR@,45,' \
  -e 's,@PCRE_PRERELEASE@,,' \
  -e 's,@PCRE_DATE@,2021-06-15,' \
  pcre.h.in > "$out/include/pcre.h"
cp pcre_chartables.c.dist "$work/gen/pcre_chartables.c"

base_cflags="-I$work/gen -I$out/include -I. ${OASIS_CFLAGS:-} ${CFLAGS:-}"
srcs="
  pcre_byte_order.c
  pcre_compile.c
  pcre_config.c
  pcre_dfa_exec.c
  pcre_exec.c
  pcre_fullinfo.c
  pcre_get.c
  pcre_globals.c
  pcre_jit_compile.c
  pcre_maketables.c
  pcre_newline.c
  pcre_ord2utf8.c
  pcre_refcount.c
  pcre_string_utils.c
  pcre_study.c
  pcre_tables.c
  pcre_ucd.c
  pcre_valid_utf8.c
  pcre_version.c
  pcre_xclass.c
  $work/gen/pcre_chartables.c
"

objs=""
for f in $srcs; do
  base=$(basename "$f" .c)
  obj="$work/objs/$base.o"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$out/lib/libpcre.a" $objs
