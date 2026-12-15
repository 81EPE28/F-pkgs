#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

host_cc="${HOST_CC:-$CC}"
yacc_cmd="${YACC:-yacc}"

work="$PWD/work"
mkdir -p "$work/src" "$work/gen" "$work/objs" "$out/bin" "$out/share/man/man1"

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
  if [ -d "$d" ] && [ -f "$d/awkgram.y" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

"$yacc_cmd" -d -b "$work/gen/awkgram" awkgram.y
if [ -f "$work/gen/awkgram.tab.c" ]; then
  tab_c="$work/gen/awkgram.tab.c"
  tab_h="$work/gen/awkgram.tab.h"
else
  tab_c="$work/gen/awkgram.c"
  tab_h="$work/gen/awkgram.h"
  cp "$tab_c" "$work/gen/awkgram.tab.c"
  cp "$tab_h" "$work/gen/awkgram.tab.h"
fi

$host_cc -I"$work/gen" -I. ${HOST_CFLAGS:-} maketab.c -o "$work/gen/maketab"
"$work/gen/maketab" "$work/gen/awkgram.tab.h" > "$work/gen/proctab.c"

base_cflags="-I$work/gen -I. ${OASIS_CFLAGS:-} ${CFLAGS:-}"
ldflags="${LDFLAGS:-} ${LIBS:--lm}"

srcs="b.c main.c parse.c tran.c lib.c run.c lex.c math.c"
objs=""
for f in $srcs; do
  obj="$work/objs/${f%.c}.o"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

for gen_c in "$work/gen/awkgram.tab.c" "$work/gen/proctab.c"; do
  obj="$work/objs/$(basename "$gen_c" .c).o"
  $CC $base_cflags -c "$gen_c" -o "$obj"
  objs="$objs $obj"
done

$CC $base_cflags $objs $ldflags -o "$out/bin/awk"

if [ -f "awk.1" ]; then
  cp "awk.1" "$out/share/man/man1/awk.1"
fi
