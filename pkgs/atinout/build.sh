set -eu

: "${CC:=tcc}"
: "${CFLAGS:=-std=c99 -Os}"
: "${LDFLAGS:=}"
: "${out:?out is required}"
: "${src:?src is required}"

cd "$src"

for p in ${PATCHES:-}; do
  patch -p1 < "$p"
done

mkdir -p "$out/bin"
"$CC" $CFLAGS -DVERSION=\"0.9.1\" atinout.c -o "$out/bin/atinout" $LDFLAGS
chmod 755 "$out/bin/atinout"
