#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs" "$out/lib" "$out/bin" "$out/share/man/man1"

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
  if [ -d "$d" ] && [ -f "$d/dnssec.c" ]; then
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

base_cflags="-I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:--lbearssl}"

common_srcs="base16.c base64.c dnssec.c key.c zone.c"
common_objs=""
for f in $common_srcs; do
  obj="$work/objs/${f%.c}.o"
  $CC $base_cflags -c "$f" -o "$obj"
  common_objs="$common_objs $obj"
done
$AR rcs "$work/objs/libcommon.a" $common_objs

for tool in ds dnskey nsec rrsig tlsa; do
  tool_obj="$work/objs/${tool}.o"
  $CC $base_cflags -c "${tool}.c" -o "$tool_obj"
  $CC $base_cflags "$tool_obj" "$work/objs/libcommon.a" $base_ldflags $libs -o "$out/bin/$tool"
  if [ -f "${tool}.1" ]; then
    cp "${tool}.1" "$out/share/man/man1/${tool}.1"
  fi
done
