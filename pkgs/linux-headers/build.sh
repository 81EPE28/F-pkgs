#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

host_cc="${HOST_CC:-$CC}"
awk_cmd="${AWK:-awk}"
oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/linux-headers}"

target_plat="${TARGET_PLATFORM:-${ARCH:-x86_64-linux}}"
case "$target_plat" in
  aarch64*) arch="arm64" ;;
  riscv64*) arch="riscv" ;;
  *) arch="x86" ;;
esac

work="$PWD/work"
mkdir -p "$work/src" "$work/host" "$out/include/linux" "$out/include/asm"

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
  if [ -d "$d" ] && [ -f "$d/Makefile" ] && [ -d "$d/include/uapi" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -f "scripts/unifdef.c" ]; then
  $host_cc ${HOST_CFLAGS:-} scripts/unifdef.c -o "$work/host/unifdef"
fi

if [ -f "$oasis_dir/version.awk" ] && [ -f "Makefile" ]; then
  "$awk_cmd" -f "$oasis_dir/version.awk" Makefile > "$out/include/linux/version.h"
fi

process_hdr() {
  in_file="$1"
  out_file="$2"
  [ -f "$in_file" ] || return 0
  mkdir -p "$(dirname "$out_file")"
  tmp_file="$work/host/hdr.tmp"
  if [ -f "$oasis_dir/header.sed" ]; then
    sed -E -f "$oasis_dir/header.sed" "$in_file" > "$tmp_file"
  else
    cp "$in_file" "$tmp_file"
  fi
  if [ -x "$work/host/unifdef" ]; then
    set +e
    "$work/host/unifdef" -U__KERNEL__ -D__EXPORTED_HEADERS__ "$tmp_file" > "$out_file"
    rc=$?
    set -e
    [ "$rc" -le 1 ]
  else
    cp "$tmp_file" "$out_file"
  fi
  rm -f "$tmp_file"
}

if [ -f "include/uapi/linux/types.h" ]; then
  find include/uapi -name '*.h' | while IFS= read -r rel; do
    strip_rel="${rel#include/uapi/}"
    process_hdr "$rel" "$out/include/$strip_rel"
  done
fi

if [ -d "arch/$arch/include/uapi" ]; then
  find "arch/$arch/include/uapi" -name '*.h' | while IFS= read -r rel; do
    strip_rel="${rel#arch/$arch/include/uapi/}"
    process_hdr "$rel" "$out/include/$strip_rel"
  done
fi

mandatory="
  auxvec.h bitsperlong.h bpf_perf_event.h byteorder.h errno.h fcntl.h
  ioctl.h ioctls.h ipcbuf.h mman.h msgbuf.h param.h poll.h posix_types.h
  ptrace.h resource.h sembuf.h setup.h shmbuf.h sigcontext.h siginfo.h
  signal.h socket.h sockios.h stat.h statfs.h swab.h termbits.h termios.h
  types.h unistd.h
"
for m in $mandatory; do
  if [ ! -e "$out/include/asm/$m" ] && [ -e "$out/include/asm-generic/$m" ]; then
    printf '#include <asm-generic/%s>\n' "$m" > "$out/include/asm/$m"
  fi
done
