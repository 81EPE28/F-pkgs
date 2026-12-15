#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

scanner="${WAYLAND_SCANNER:-wayland-scanner}"

work="$PWD/work"
mkdir -p "$work/src" "$work/gen/protocol" "$work/objs/intel" "$out/lib" "$out/include/wld"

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
  if [ -d "$d" ] && [ -f "$d/wld.h" ] && [ -f "$d/wayland.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -f "protocol/wayland-drm.xml" ]; then
  "$scanner" client-header protocol/wayland-drm.xml "$work/gen/protocol/wayland-drm-client-protocol.h"
  "$scanner" server-header protocol/wayland-drm.xml "$work/gen/protocol/wayland-drm-server-protocol.h"
  "$scanner" private-code protocol/wayland-drm.xml "$work/gen/wayland-drm-protocol.c"
fi

inc_flags=""
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

driver_cflags=""
srcs="
  buffer.c
  buffered_surface.c
  color.c
  context.c
  drm.c
  dumb.c
  font.c
  renderer.c
  surface.c
  pixman.c
  wayland.c
  wayland-shm.c
  wayland-drm.c
"

if [ "${WITH_DRM_INTEL:-0}" = "1" ]; then
  driver_cflags="$driver_cflags -D WITH_DRM_INTEL"
  [ -n "${LIBDRM_INTEL_INC:-}" ] && driver_cflags="$driver_cflags -isystem $LIBDRM_INTEL_INC"
  srcs="$srcs intel.c intel/batch.c"
fi

if [ "${WITH_DRM_NOUVEAU:-0}" = "1" ]; then
  driver_cflags="$driver_cflags -D WITH_DRM_NOUVEAU"
  [ -n "${LIBDRM_NOUVEAU_INC:-}" ] && driver_cflags="$driver_cflags -isystem $LIBDRM_NOUVEAU_INC"
  srcs="$srcs nouveau.c"
fi

base_cflags="-D WITH_WAYLAND_SHM -D WITH_WAYLAND_DRM -I$work/gen -I. $driver_cflags $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"

objs=""
if [ -f "$work/gen/wayland-drm-protocol.c" ]; then
  proto_obj="$work/objs/wayland-drm-protocol.o"
  $CC $base_cflags -c "$work/gen/wayland-drm-protocol.c" -o "$proto_obj"
  objs="$objs $proto_obj"
fi

for f in $srcs; do
  obj="$work/objs/${f%.c}.o"
  mkdir -p "$(dirname "$obj")"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$out/lib/libwld.a" $objs

for hdr in drm.h pixman.h wayland.h wld.h; do
  if [ -f "$hdr" ]; then
    cp "$hdr" "$out/include/wld/$hdr"
  fi
done
