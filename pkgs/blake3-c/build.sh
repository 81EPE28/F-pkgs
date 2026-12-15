#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

work="$PWD/work"
mkdir -p "$work/src" "$work/objs" "$out/include" "$out/lib"

if [ -d "$src" ]; then
  cp -R "$src/." "$work/src/"
else
  cp "$src" "$work/src/"
fi

c_dir="$work/src/c"
[ -d "$c_dir" ] || c_dir="$work/src"

simd_defs="-DBLAKE3_NO_SSE2 -DBLAKE3_NO_SSE41 -DBLAKE3_NO_AVX2 -DBLAKE3_NO_AVX512"
objs=""

for f in blake3.c blake3_dispatch.c blake3_portable.c; do
  obj="$work/objs/${f%.c}.o"
  $CC -std=c99 -Os $simd_defs -I"$c_dir" ${CFLAGS:-} -c "$c_dir/$f" -o "$obj"
  objs="$objs $obj"
done

$AR rcs "$work/libblake3.a" $objs
cp "$c_dir/blake3.h" "$out/include/blake3.h"
cp "$work/libblake3.a" "$out/lib/libblake3.a"
chmod 644 "$out/include/blake3.h" "$out/lib/libblake3.a"
