#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"
: "${GZIP_BIN:=gzip}"

work="$PWD/work"
mkdir -p "$work/src" "$work/gen" "$work/objs" "$work/bin" "$out/bin" "$out/share/man/man5" "$out/share/man/man8"

case "$src" in
  *.tar.gz|*.tgz) gzip -dc "$src" | tar -xf - -C "$work/src" ;;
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
  if [ -d "$d" ] && [ -d "$d/perp" ] && [ -d "$d/lasagna" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

inc_flags="-Ilasagna -I$work/gen"
for sub in $(find lasagna -mindepth 1 -type d | sort); do
  inc_flags="$inc_flags -I$sub"
done
base_cflags="-O2 -std=c99 -D_GNU_SOURCE $inc_flags ${CFLAGS:-}"

$CC $base_cflags lasagna/outvec/mk_outvec.c -o "$work/gen/mk_outvec"
$CC $base_cflags lasagna/rlimit/mk_rlimit.c -o "$work/gen/mk_rlimit"
$CC $base_cflags lasagna/sysstr/mksysstr.c -o "$work/gen/mksysstr"

"$work/gen/mk_outvec" > "$work/gen/outvec_STDOUT.h"
"$work/gen/mk_rlimit" > "$work/gen/rlimit_defs.c.in"
"$work/gen/mksysstr" errno > "$work/gen/sysstr_errno.c.in"
"$work/gen/mksysstr" signo > "$work/gen/sysstr_signo.c.in"

objs=""
for f in $(find lasagna -name '*.c' ! -name 'mk_*.c' ! -name 'mksysstr.c' ! -name 'iobuf_getnets.c' ! -name 'iobuf_getrec.c' | sort); do
  rel="${f%.c}.o"
  obj="$work/objs/$rel"
  mkdir -p "$(dirname "$obj")"
  $CC $base_cflags -c "$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$work/libasagna.a" $objs

for mod in perpd perpd_conn perpd_svdef; do
  $CC $base_cflags -c "perp/$mod.c" -o "$work/objs/perp_$mod.o"
done
$CC $base_cflags "$work/objs/perp_perpd.o" "$work/objs/perp_perpd_conn.o" "$work/objs/perp_perpd_svdef.o" "$work/libasagna.a" ${LDFLAGS:-} -o "$work/bin/perpd"

for cmd in perpboot perpctl perphup perpls perpok perpstat; do
  $CC $base_cflags "perp/$cmd.c" "$work/libasagna.a" ${LDFLAGS:-} -o "$work/bin/$cmd"
done

$CC $base_cflags -DTINYLOG_ZIP="\"$GZIP_BIN\"" -DZIP_EXT="\".gz\"" perp/tinylog.c "$work/libasagna.a" ${LDFLAGS:-} -o "$work/bin/tinylog"

for tool in runargs runargv0 runchoom rundetach rundeux runenv runfile runlimit runlock runpause runsession runtool runtrap runuid catargs catenv catlimits catuid; do
  $CC $base_cflags "runtools/$tool.c" "$work/libasagna.a" ${LDFLAGS:-} -o "$work/bin/$tool"
done

cp "$work/bin"/* "$out/bin/"
chmod 755 "$out/bin"/*
cp perp/man/*.5 "$out/share/man/man5/"
cp perp/man/*.8 runtools/man/*.8 "$out/share/man/man8/"
chmod 644 "$out/share/man/man5"/* "$out/share/man/man8"/*
