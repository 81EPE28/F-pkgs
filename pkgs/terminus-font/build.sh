#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"

awk_cmd="${AWK:-awk}"
oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/terminus-font}"

work="$PWD/work"
mkdir -p "$work/src" "$out/share/fonts/terminus"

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
  if [ -d "$d" ] && [ -d "$d/uni" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

fonts="
  ter-u12n.bdf ter-u12b.bdf
  ter-u14n.bdf ter-u14b.bdf
  ter-u16n.bdf ter-u16b.bdf
  ter-u20n.bdf ter-u20b.bdf
  ter-u22n.bdf ter-u22b.bdf
  ter-u24n.bdf ter-u24b.bdf
  ter-u28n.bdf ter-u28b.bdf
  ter-u32n.bdf ter-u32b.bdf
"

for font in $fonts; do
  if [ -f "$font" ] && [ -f "$oasis_dir/ucstoany.awk" ] && [ -f "uni/x11gr.uni" ] && [ -f "uni/10646-1.uni" ]; then
    "$awk_cmd" -v font="$top/$font" -v charset=ISO10646-1 -f "$oasis_dir/ucstoany.awk" uni/x11gr.uni uni/10646-1.uni "$font" > "$out/share/fonts/terminus/$font"
  elif [ -f "$font" ]; then
    cp "$font" "$out/share/fonts/terminus/$font"
  fi
done
