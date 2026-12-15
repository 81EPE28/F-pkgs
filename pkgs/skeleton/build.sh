#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

work="$PWD/work"
mkdir -p "$work/src" "$out/bin" "$out/libexec"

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
  if [ -d "$d" ] && [ -f "$d/applyperms.c" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

for d in boot dev etc home mnt proc run sys tmp var var/db var/empty var/log usr; do
  mkdir -p "$out/$d"
done
chmod 700 "$out/root" 2>/dev/null || mkdir -p "$out/root"
ln -sfn ../etc/plumb "$out/bin/plumb"
ln -sfn ../bin "$out/usr/bin"

cflags="-I. ${OASIS_CFLAGS:-} ${CFLAGS:-}"
ldflags="${LDFLAGS:-} ${LIBS:-}"

$CC $cflags applyperms.c $ldflags -o "$out/libexec/applyperms"
$CC $cflags mergeperms.c $ldflags -o "$out/libexec/mergeperms"
