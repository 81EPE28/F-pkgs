#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/u-boot}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs/tools" "$work/objs/common" "$work/objs/lib" "$out/bin"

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
  if [ -d "$d" ] && [ -d "$d/tools" ] && [ -f "$d/include/compiler.h" ]; then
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
[ -n "${LINUX_HEADERS_INC:-}" ] && inc_flags="$inc_flags -isystem $LINUX_HEADERS_INC"
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

lib_flags=""
for d in ${DEPS_LIB:-}; do
  lib_flags="$lib_flags -L$d"
done

base_cflags="-D USE_HOSTCC -I. -Itools $inc_flags -Iinclude -include include/compiler.h ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:-}"

common_srcs="
  tools/aisimage.c tools/atmelimage.c tools/default_image.c tools/imagetool.c
  tools/imx8image.c tools/imx8mimage.c tools/kwbimage.c tools/lpc32xximage.c
  tools/mxsimage.c tools/omapimage.c tools/os_support.c tools/pblimage.c
  tools/pbl_crc32.c tools/vybridimage.c tools/stm32image.c tools/rkcommon.c
  tools/rkimage.c tools/rksd.c tools/rkspi.c tools/socfpgaimage.c
  tools/ublimage.c tools/zynqimage.c tools/zynqmpimage.c tools/zynqmpbif.c
  tools/gpimage.c tools/gpimage-common.c tools/mtk_image.c
  common/bootm.c common/image.c common/hash.c
  lib/crc16.c lib/crc32.c lib/fdtdec.c lib/md5.c lib/rc4.c
  lib/sha1.c lib/sha256.c
"

objs=""
for f in $common_srcs; do
  if [ -f "$f" ]; then
    obj="$work/objs/${f%.c}.o"
    mkdir -p "$(dirname "$obj")"
    $CC $base_cflags -c "$f" -o "$obj"
    objs="$objs $obj"
  fi
done

if [ -f "lib/sha512.c" ]; then
  sha512_obj="$work/objs/lib/sha512.o"
  $CC $base_cflags -D CONFIG_SHA384 -D CONFIG_SHA512 -c "lib/sha512.c" -o "$sha512_obj"
  objs="$objs $sha512_obj"
fi

for extra in ${EXTRA_OBJS:-}; do
  [ -n "$extra" ] && objs="$objs $extra"
done

if [ -f "tools/mkimage.c" ] && [ -n "$objs" ]; then
  $CC $base_cflags "tools/mkimage.c" $objs $base_ldflags $libs -o "$out/bin/mkimage"
  chmod 755 "$out/bin/mkimage"
fi

if [ -f "tools/dumpimage.c" ] && [ -n "$objs" ]; then
  $CC $base_cflags "tools/dumpimage.c" $objs $base_ldflags $libs -o "$out/bin/dumpimage"
  chmod 755 "$out/bin/dumpimage"
fi
