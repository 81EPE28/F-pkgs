#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/libjpeg-turbo}"

work="$PWD/work"
mkdir -p "$work/src" "$work/gen/include" "$work/objs" "$out/lib" "$out/include"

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
  if [ -d "$d" ] && [ -f "$d/jpeglib.h" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -n "${JCONFIGINT_H:-}" ] && [ -f "$JCONFIGINT_H" ]; then
  cp "$JCONFIGINT_H" "$work/gen/jconfigint.h"
elif [ -f "$oasis_dir/jconfigint.h" ]; then
  cp "$oasis_dir/jconfigint.h" "$work/gen/jconfigint.h"
else
  cat << 'CFG_EOF' > "$work/gen/jconfigint.h"
#define BUILD "oasis"
#define INLINE __inline__
#define BITS_IN_JSAMPLE 8
#define HAVE_STDLIB_H 1
#define HAVE_STDDEF_H 1
#define SIZEOF_SIZE_T 8
#define HAVE_UNSIGNED_CHAR 1
#define HAVE_UNSIGNED_SHORT 1
CFG_EOF
fi

inc_flags=""
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -I$d"
done

base_cflags="-I$work/gen -I$work/gen/include -I. $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"

srcs="
  jcapimin.c jcapistd.c jccoefct.c jccolor.c jcdctmgr.c jchuff.c
  jcicc.c jcinit.c jcmainct.c jcmarker.c jcmaster.c jcomapi.c jcparam.c
  jcphuff.c jcprepct.c jcsample.c jctrans.c jdapimin.c jdapistd.c jdatadst.c
  jdatasrc.c jdcoefct.c jdcolor.c jddctmgr.c jdhuff.c jdicc.c jdinput.c
  jdmainct.c jdmarker.c jdmaster.c jdmerge.c jdphuff.c jdpostct.c jdsample.c
  jdtrans.c jerror.c jfdctflt.c jfdctfst.c jfdctint.c jidctflt.c jidctfst.c
  jidctint.c jidctred.c jquant1.c jquant2.c jutils.c jmemmgr.c jmemnobs.c
  jaricom.c jcarith.c jdarith.c jsimd_none.c
"

objs=""
for f in $srcs; do
  if [ -f "$f" ]; then
    obj="$work/objs/${f%.c}.o"
    $CC $base_cflags -c "$f" -o "$obj"
    objs="$objs $obj"
  fi
done

[ -n "$objs" ] && $AR rcs "$out/lib/libjpeg-turbo.a" $objs

for h in jmorecfg.h jpeglib.h; do
  [ -f "$h" ] && cp "$h" "$out/include/$h"
done
if [ -n "${JCONFIG_H:-}" ] && [ -f "$JCONFIG_H" ]; then
  cp "$JCONFIG_H" "$out/include/jconfig.h"
elif [ -f "$oasis_dir/jconfig.h" ]; then
  cp "$oasis_dir/jconfig.h" "$out/include/jconfig.h"
fi
cp "$work/gen/jconfigint.h" "$out/include/jconfigint.h"
