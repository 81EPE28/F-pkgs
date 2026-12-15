#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

m4_cmd="${M4:-m4}"

work="$PWD/work"
mkdir -p "$work/src" "$work/gen" "$work/objs/libelf" "$out/lib" "$out/include/sys"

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
  if [ -d "$d" ] && [ -d "$d/libelf" ] && [ -d "$d/common" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -f "libelf/libelf_convert.m4" ]; then
  "$m4_cmd" -D SRCDIR="$top/libelf" libelf/libelf_convert.m4 > "$work/gen/libelf_convert.c"
fi
if [ -f "libelf/libelf_fsize.m4" ]; then
  "$m4_cmd" -D SRCDIR="$top/libelf" libelf/libelf_fsize.m4 > "$work/gen/libelf_fsize.c"
fi
if [ -f "libelf/libelf_msize.m4" ]; then
  "$m4_cmd" -D SRCDIR="$top/libelf" libelf/libelf_msize.m4 > "$work/gen/libelf_msize.c"
fi
if [ -f "common/sys/elfdefinitions.m4" ]; then
  "$m4_cmd" -I common/sys common/sys/elfdefinitions.m4 > "$out/include/sys/elfdefinitions.h"
fi

[ -f "libelf/libelf.h" ] && cp "libelf/libelf.h" "$out/include/libelf.h"
[ -f "libelf/gelf.h" ] && cp "libelf/gelf.h" "$out/include/gelf.h"
[ -f "common/elfdefinitions.h" ] && cp "common/elfdefinitions.h" "$out/include/elfdefinitions.h"

inc_flags=""
[ -n "${OPENBSD_INC:-}" ] && inc_flags="$inc_flags -isystem $OPENBSD_INC"
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

base_cflags="-I$out/include -I$work/gen -Icommon -Ilibelf $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"

libelf_srcs="
  elf.c elf_begin.c elf_cntl.c elf_end.c elf_errmsg.c elf_errno.c
  elf_data.c elf_fill.c elf_flag.c elf_getarhdr.c elf_getarsym.c
  elf_getbase.c elf_getident.c elf_getversion.c elf_hash.c elf_kind.c
  elf_memory.c elf_next.c elf_open.c elf_rand.c elf_rawfile.c
  elf_phnum.c elf_shnum.c elf_shstrndx.c elf_scn.c elf_strptr.c
  elf_update.c elf_version.c
  gelf_cap.c gelf_checksum.c gelf_dyn.c gelf_ehdr.c gelf_getclass.c
  gelf_fsize.c gelf_move.c gelf_phdr.c gelf_rel.c gelf_rela.c
  gelf_shdr.c gelf_sym.c gelf_syminfo.c gelf_symshndx.c gelf_xlate.c
  libelf_align.c libelf_allocate.c libelf_ar.c libelf_ar_util.c
  libelf_checksum.c libelf_data.c libelf_ehdr.c libelf_elfmachine.c
  libelf_extended.c libelf_memory.c libelf_open.c libelf_phdr.c
  libelf_shdr.c libelf_xlate.c
"

objs=""
for f in $libelf_srcs; do
  if [ -f "libelf/$f" ]; then
    obj="$work/objs/libelf/${f%.c}.o"
    $CC $base_cflags -c "libelf/$f" -o "$obj"
    objs="$objs $obj"
  fi
done

for gen_c in "$work/gen/libelf_convert.c" "$work/gen/libelf_fsize.c" "$work/gen/libelf_msize.c"; do
  if [ -f "$gen_c" ]; then
    obj="$work/objs/$(basename "$gen_c" .c).o"
    $CC $base_cflags -c "$gen_c" -o "$obj"
    objs="$objs $obj"
  fi
done

[ -n "$objs" ] && $AR rcs "$out/lib/libelf.a" $objs
