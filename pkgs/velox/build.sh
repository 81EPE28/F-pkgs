#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

scanner="${WAYLAND_SCANNER:-wayland-scanner}"
prefix_val="${PREFIX:-$out}"
libexec_dir="${VELOX_LIBEXEC:-$prefix_val/libexec/velox}"

work="$PWD/work"
mkdir -p "$work/src" "$work/gen/protocol" "$work/objs" "$out/bin" "$out/libexec/velox" "$out/share/doc/velox"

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
  if [ -d "$d" ] && [ -f "$d/velox.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -f "protocol/velox.xml" ]; then
  "$scanner" client-header protocol/velox.xml "$work/gen/protocol/velox-client-protocol.h"
  "$scanner" server-header protocol/velox.xml "$work/gen/protocol/velox-server-protocol.h"
  "$scanner" private-code protocol/velox.xml "$work/gen/velox-protocol.c"
fi

if [ -n "${SWC_INC:-}" ] && [ -f "$SWC_INC/swc-client-protocol.h" ]; then
  cp "$SWC_INC/swc-client-protocol.h" "$work/gen/protocol/swc-client-protocol.h"
fi

inc_flags=""
lib_flags=""
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done
for d in ${DEPS_LIB:-}; do
  lib_flags="$lib_flags -L$d"
done

base_cflags="-I$work/gen -I. -D VELOX_LIBEXEC=\"$libexec_dir\" $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:--lswc -lwld -lwayland-server -lwayland-client -lpixman-1 -lxkbcommon -lfontconfig}"

if [ -f "$work/gen/velox-protocol.c" ]; then
  $CC $base_cflags -c "$work/gen/velox-protocol.c" -o "$work/objs/velox-protocol.o"
fi

velox_objs=""
for f in config.c layout.c screen.c tag.c util.c velox.c window.c; do
  obj="$work/objs/${f%.c}.o"
  $CC $base_cflags -c "$f" -o "$obj"
  velox_objs="$velox_objs $obj"
done
[ -f "$work/objs/velox-protocol.o" ] && velox_objs="$velox_objs $work/objs/velox-protocol.o"
[ -n "${SWC_PROTO_OBJ:-}" ] && velox_objs="$velox_objs $SWC_PROTO_OBJ"

$CC $base_cflags $velox_objs $base_ldflags $libs -o "$out/bin/velox"

bar_obj="$work/objs/status_bar.o"
$CC $base_cflags -c "clients/status_bar.c" -o "$bar_obj"
bar_objs="$bar_obj"
[ -f "$work/objs/velox-protocol.o" ] && bar_objs="$bar_objs $work/objs/velox-protocol.o"
[ -n "${SWC_PROTO_OBJ:-}" ] && bar_objs="$bar_objs $SWC_PROTO_OBJ"

$CC $base_cflags $bar_objs $base_ldflags $libs -o "$out/libexec/velox/status_bar"

if [ -f "velox.conf.sample" ]; then
  cp "velox.conf.sample" "$out/share/doc/velox/velox.conf.sample"
fi
