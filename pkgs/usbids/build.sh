#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"

work="$PWD/work"
mkdir -p "$work/src" "$out/share/misc"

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
if [ ! -f "$top/usb.ids" ]; then
  for d in "$work/src"/*; do
    if [ -d "$d" ] && [ -f "$d/usb.ids" ]; then
      top="$d"
      break
    fi
  done
fi
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -f "usb.ids" ]; then
  cp "usb.ids" "$out/share/misc/usb.ids"
  chmod 644 "$out/share/misc/usb.ids"
fi
