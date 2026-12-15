#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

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
  if [ -d "$d" ] && [ -f "$d/fspec-hash.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

inc_flags=""
lib_flags=""
[ -n "${B3SUM_INC:-}" ] && inc_flags="$inc_flags -I$B3SUM_INC"
[ -n "${B3SUM_LIB:-}" ] && lib_flags="$lib_flags -L$B3SUM_LIB"

base_cflags="-I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
b3_libs="${B3SUM_LIBS:--lblake3}"
extra_libs="${LIBS:-}"

common_srcs="fatal.c parse.c reallocarray.c"
common_objs=""
for f in $common_srcs; do
  obj="$work/objs/${f%.c}.o"
  $CC $base_cflags -c "$f" -o "$obj"
  common_objs="$common_objs $obj"
done
$AR rcs "$work/objs/libcommon.a" $common_objs

for tool in fspec-sort fspec-tar; do
  tool_obj="$work/objs/${tool}.o"
  $CC $base_cflags -c "${tool}.c" -o "$tool_obj"
  $CC $base_cflags "$tool_obj" "$work/objs/libcommon.a" $base_ldflags $extra_libs -o "$out/bin/$tool"
done

hash_obj="$work/objs/fspec-hash.o"
$CC $base_cflags -c "fspec-hash.c" -o "$hash_obj"
$CC $base_cflags "$hash_obj" "$work/objs/libcommon.a" $base_ldflags $b3_libs $extra_libs -o "$out/bin/fspec-hash"
