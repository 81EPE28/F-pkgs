#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs" "$out/lib" "$out/include" "$out/bin" "$out/share/man/man1"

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
  if [ -d "$d" ] && [ -f "$d/x509cert.h" ] && [ -f "$d/cert.c" ]; then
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
[ -n "${BEARSSL_INC:-}" ] && inc_flags="$inc_flags -I$BEARSSL_INC"
[ -n "${BEARSSL_LIB:-}" ] && lib_flags="$lib_flags -L$BEARSSL_LIB"
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -I$d"
done
for d in ${DEPS_LIB:-}; do
  lib_flags="$lib_flags -L$d"
done

base_cflags="-I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:--lbearssl}"

lib_srcs="cert.c der.c dn.c dn_string.c oid.c pkey.c req.c san.c sign.c"
lib_objs=""
for f in $lib_srcs; do
  obj="$work/objs/${f%.c}.o"
  $CC $base_cflags -c "$f" -o "$obj"
  lib_objs="$lib_objs $obj"
done
$AR rcs "$work/objs/libx509cert.a" $lib_objs

exe_obj="$work/objs/x509cert.o"
$CC $base_cflags -c "x509cert.c" -o "$exe_obj"
$CC $base_cflags "$exe_obj" "$work/objs/libx509cert.a" $base_ldflags $libs -o "$out/bin/x509cert"

if [ -f "x509cert.h" ]; then
  cp "x509cert.h" "$out/include/x509cert.h"
fi
if [ -f "x509cert.1" ]; then
  cp "x509cert.1" "$out/share/man/man1/x509cert.1"
fi
