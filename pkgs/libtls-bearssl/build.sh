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
  if [ -d "$d" ] && [ -f "$d/tls.h" ] && [ -f "$d/bearssl.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

inc_flags=""
[ -n "${BEARSSL_INC:-}" ] && inc_flags="$inc_flags -isystem $BEARSSL_INC"
[ -n "${BSD_INC:-}" ] && inc_flags="$inc_flags -isystem $BSD_INC"
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

base_cflags="-I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"

srcs="
  tls.c
  tls_bio_cb.c
  tls_client.c
  tls_config.c
  tls_conninfo.c
  tls_keypair.c
  tls_ocsp.c
  tls_peer.c
  tls_server.c
  tls_util.c
  tls_verify.c
  bearssl.c
"

objs=""
for f in $srcs; do
  obj="$work/objs/${f%.c}.o"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$out/lib/libtls.a" $objs

if [ -f "tls.h" ]; then
  cp "tls.h" "$out/include/tls.h"
fi
