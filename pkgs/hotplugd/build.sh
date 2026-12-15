#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

work="$PWD/work"
mkdir -p "$work/src" "$out/bin" "$out/libexec/hotplugd"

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
  if [ -d "$d" ] && [ -f "$d/hotplugd.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

prefix_val="${PREFIX:-$out}"
inc_flags=""
[ -n "${LINUX_HEADERS_INC:-}" ] && inc_flags="$inc_flags -isystem $LINUX_HEADERS_INC"

cflags="-I. -D PREFIX=\"$prefix_val\" $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
ldflags="${LDFLAGS:-} ${LIBS:-}"

$CC $cflags hotplugd.c $ldflags -o "$out/bin/hotplugd"
$CC $cflags ata_id.c $ldflags -o "$out/libexec/hotplugd/ata_id"
$CC $cflags trigger.c $ldflags -o "$out/libexec/hotplugd/trigger"
