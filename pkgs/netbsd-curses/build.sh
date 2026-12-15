#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"
: "${AR:=ar}"

host_cc="${HOST_CC:-$CC}"
oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/netbsd-curses}"
prefix_val="${PREFIX:-$out}"

work="$PWD/work"
mkdir -p "$work/src" "$work/host" "$work/gen" "$work/objs" \
  "$out/bin" "$out/lib" "$out/include" "$out/share/misc" \
  "$out/share/man/man1" "$out/share/man/man3" "$out/share/man/man5"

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
  if [ -d "$d" ] && [ -d "$d/lib/libcurses" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

host_inc="-I$work/gen -Icompat -Ilib/libterminfo"
if [ -f "compat/mi_vector_hash.c" ]; then
  $host_cc $host_inc ${HOST_CFLAGS:-} -c compat/mi_vector_hash.c -o "$work/host/mi_vector_hash.o"
fi
if [ -f "compat/cdbw.c" ]; then
  $host_cc $host_inc ${HOST_CFLAGS:-} -c compat/cdbw.c -o "$work/host/cdbw.o"
fi

if [ -f "usr.bin/nbperf/nbperf.c" ]; then
  $host_cc $host_inc ${HOST_CFLAGS:-} \
    usr.bin/nbperf/nbperf.c \
    usr.bin/nbperf/nbperf-bdz.c \
    usr.bin/nbperf/nbperf-chm.c \
    usr.bin/nbperf/nbperf-chm3.c \
    usr.bin/nbperf/graph2.c \
    usr.bin/nbperf/graph3.c \
    "$work/host/mi_vector_hash.o" \
    -o "$work/host/nbperf"
fi

if [ -x "$work/host/nbperf" ] && [ -x "lib/libterminfo/genhash" ]; then
  TOOL_NBPERF="$work/host/nbperf" sh lib/libterminfo/genhash lib/libterminfo/term.h > "$work/gen/hash.c"
fi
if [ -x "$work/host/nbperf" ] && [ -x "lib/libterminfo/genthash" ]; then
  TOOL_NBPERF="$work/host/nbperf" sh lib/libterminfo/genthash lib/libterminfo/termcap_map.c > "$work/gen/termcap_hash.c"
fi

if [ -f "$work/gen/hash.c" ]; then
  $host_cc $host_inc ${HOST_CFLAGS:-} -c "$work/gen/hash.c" -o "$work/host/hash.o"
fi

if [ -f "usr.bin/tic/tic.c" ] && [ -f "lib/libterminfo/compile.c" ]; then
  $host_cc $host_inc ${HOST_CFLAGS:-} \
    usr.bin/tic/tic.c \
    lib/libterminfo/compile.c \
    "$work/host/cdbw.o" \
    "$work/host/mi_vector_hash.o" \
    "$work/host/hash.o" \
    -o "$work/host/tic"
fi

if [ -x "$work/host/tic" ] && [ -f "share/terminfo/terminfo" ]; then
  "$work/host/tic" -Sx -o "$work/gen/compiled_terms.c" share/terminfo/terminfo dumb
  "$work/host/tic" -x -o "$out/share/misc/terminfo.cdb" share/terminfo/terminfo
fi

base_cflags="-I$work/gen -Icompat -Ilib/libcurses -Ilib/libterminfo -Ilib/libform -Ilib/libmenu -Ilib/libpanel -I. -D _XOPEN_SOURCE=700 -D TERMINFO_DB -D _PATH_TERMINFO=\"$prefix_val/share/misc/terminfo\" ${OASIS_CFLAGS:-} ${CFLAGS:-}"
ldflags="${LDFLAGS:-} ${LIBS:-}"

compile_list() {
  prefix_dir="$1"
  shift
  for f in "$@"; do
    src_file="$f"
    [ -n "$prefix_dir" ] && src_file="$prefix_dir/$f"
    if [ -f "$src_file" ]; then
      obj="$work/objs/${src_file%.c}.o"
      mkdir -p "$(dirname "$obj")"
      $CC $base_cflags -c "$src_file" -o "$obj"
    fi
  done
}

terminfo_srcs="term.c ti.c setupterm.c curterm.c tparm.c tputs.c compile.c termcap.c"
compile_list "lib/libterminfo" $terminfo_srcs
compile_list "" "compat/cdbr.c" "compat/mi_vector_hash.c"
if [ -f "$work/gen/hash.c" ]; then
  $CC $base_cflags -c "$work/gen/hash.c" -o "$work/objs/gen_hash.o"
fi

ti_objs=""
for f in $terminfo_srcs; do
  [ -f "$work/objs/lib/libterminfo/${f%.c}.o" ] && ti_objs="$ti_objs $work/objs/lib/libterminfo/${f%.c}.o"
done
for extra in "$work/objs/compat/cdbr.o" "$work/objs/compat/mi_vector_hash.o" "$work/objs/gen_hash.o"; do
  [ -f "$extra" ] && ti_objs="$ti_objs $extra"
done
[ -n "$ti_objs" ] && $AR rcs "$out/lib/libterminfo.a" $ti_objs

curses_srcs="
  acs.c addbytes.c addch.c addchnstr.c addnstr.c attributes.c
  background.c bell.c border.c box.c chgat.c clear.c clearok.c
  clrtobot.c clrtoeol.c color.c copywin.c cr_put.c
  ctrace.c cur_hash.c curs_set.c
  curses.c delch.c deleteln.c delwin.c echochar.c erase.c fileio.c
  flushok.c fullname.c getch.c getstr.c getyx.c id_subwins.c idlok.c
  idcok.c immedok.c inch.c inchstr.c initscr.c insch.c insdelln.c
  insertln.c insstr.c instr.c keypad.c keyname.c leaveok.c line.c
  meta.c mouse.c move.c
  mvwin.c newwin.c nodelay.c notimeout.c overlay.c overwrite.c pause.c
  printw.c putchar.c refresh.c resize.c ripoffline.c scanw.c screen.c
  scroll.c scrollok.c setterm.c slk.c standout.c syncok.c timeout.c
  toucholap.c touchwin.c tstp.c tty.c unctrl.c underscore.c version.c
  cchar.c add_wch.c add_wchstr.c addwstr.c echo_wchar.c ins_wch.c
  ins_wstr.c get_wch.c get_wstr.c in_wch.c in_wchstr.c
  inwstr.c
"
compile_list "lib/libcurses" $curses_srcs
c_objs=""
for f in $curses_srcs; do
  [ -f "$work/objs/lib/libcurses/${f%.c}.o" ] && c_objs="$c_objs $work/objs/lib/libcurses/${f%.c}.o"
done
[ -n "$c_objs" ] && $AR rcs "$out/lib/libcurses.a" $c_objs

panel_srcs="
  _deck.c above.c below.c bottom.c del.c getuser.c hidden.c hide.c move.c
  new.c replace.c setuser.c show.c top.c update.c window.c
"
compile_list "lib/libpanel" $panel_srcs
p_objs=""
for f in $panel_srcs; do
  [ -f "$work/objs/lib/libpanel/${f%.c}.o" ] && p_objs="$p_objs $work/objs/lib/libpanel/${f%.c}.o"
done
[ -n "$p_objs" ] && $AR rcs "$out/lib/libpanel.a" $p_objs

for tool in infocmp tabs tic tput; do
  src_c="usr.bin/$tool/$tool.c"
  if [ -f "$src_c" ]; then
    extra_c=""
    [ "$tool" = "tic" ] && [ -f "compat/cdbw.c" ] && extra_c="compat/cdbw.c"
    $CC $base_cflags "$src_c" $extra_c "$out/lib/libterminfo.a" $ldflags -o "$out/bin/$tool"
  fi
done

if [ -d "usr.bin/tset" ]; then
  tset_objs=""
  for f in usr.bin/tset/*.c; do
    [ -f "$f" ] || continue
    obj="$work/objs/${f%.c}.o"
    mkdir -p "$(dirname "$obj")"
    $CC $base_cflags -c "$f" -o "$obj"
    tset_objs="$tset_objs $obj"
  done
  [ -n "$tset_objs" ] && $CC $base_cflags $tset_objs "$out/lib/libterminfo.a" $ldflags -o "$out/bin/tset"
  ln -sfn tset "$out/bin/reset"
fi

[ -f "lib/libcurses/curses.h" ] && cp "lib/libcurses/curses.h" "$out/include/curses.h"
[ -f "lib/libcurses/unctrl.h" ] && cp "lib/libcurses/unctrl.h" "$out/include/unctrl.h"
[ -f "lib/libterminfo/term.h" ] && cp "lib/libterminfo/term.h" "$out/include/term.h"
[ -f "lib/libterminfo/termcap.h" ] && cp "lib/libterminfo/termcap.h" "$out/include/termcap.h"
[ -f "lib/libpanel/panel.h" ] && cp "lib/libpanel/panel.h" "$out/include/panel.h"

for m in usr.bin/infocmp/infocmp.1 usr.bin/tabs/tabs.1 usr.bin/tic/tic.1 usr.bin/tput/tput.1 usr.bin/tset/tset.1; do
  [ -f "$m" ] && cp "$m" "$out/share/man/man1/$(basename "$m")"
done
