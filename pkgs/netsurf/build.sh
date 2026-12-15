#!/bin/sh
set -eu

: "${src:?}"
: "${out:?}"
: "${CC:=tcc}"

host_cc="${HOST_CC:-$CC}"
awk_cmd="${AWK:-awk}"
oasis_dir="${OASIS_PKG_DIR:-/home/omen/Documents/Fshix/oasis/pkg/netsurf}"

work="$PWD/work"
mkdir -p "$work/src" "$work/host" "$work/gen" "$work/objs" \
  "$out/bin" "$out/share/netsurf/icons" "$out/share/man/man1"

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
  if [ -d "$d" ] && [ -d "$d/content" ] && [ -d "$d/desktop" ]; then
    top="$d"
    break
  fi
done
cd "$top"

for p in ${PATCHES:-}; do
  [ -n "$p" ] && patch -p1 < "$p"
done

if [ -f "frontends/framebuffer/convert_image.c" ]; then
  $host_cc ${HOST_CFLAGS:-} frontends/framebuffer/convert_image.c -o "$work/host/convert_image" ${HOST_LDFLAGS:-}
fi

if [ -f "$oasis_dir/messages.awk" ] && [ -f "resources/FatMessages" ]; then
  "$awk_cmd" -f "$oasis_dir/messages.awk" -v lang=en -v filter=any resources/FatMessages > "$out/share/netsurf/Messages"
fi

if [ -f "docs/netsurf-fb.1" ]; then
  sed 's,netsurf-fb,netsurf,g' docs/netsurf-fb.1 > "$out/share/man/man1/netsurf.1"
fi

inc_flags=""
[ -f "$oasis_dir/config.h" ] && inc_flags="$inc_flags -include $oasis_dir/config.h"
[ -d "$oasis_dir" ] && inc_flags="$inc_flags -I$oasis_dir"
for d in ${DEPS_INC:-}; do
  inc_flags="$inc_flags -isystem $d"
done

lib_flags=""
for d in ${DEPS_LIB:-}; do
  lib_flags="$lib_flags -L$d"
done

base_cflags="-I$work/gen -I. -Iinclude -Ifrontends -Icontent/handlers $inc_flags ${OASIS_CFLAGS:-} ${CFLAGS:-}"
base_ldflags="$lib_flags ${LDFLAGS:-}"
libs="${LIBS:--lcurl -lfreetype -ljpeg -lpng -lxkbcommon -lpixman-1 -lutf8proc -lwayland-client -lwayland-cursor -lz}"

srcs="
  desktop/cookie_manager.c desktop/knockout.c desktop/hotlist.c desktop/mouse.c
  desktop/plot_style.c desktop/print.c desktop/search.c desktop/searchweb.c
  desktop/scrollbar.c desktop/textarea.c desktop/version.c desktop/system_colour.c
  desktop/local_history.c desktop/global_history.c desktop/treeview.c desktop/page-info.c
  desktop/browser.c desktop/browser_window.c desktop/browser_history.c
  desktop/download.c desktop/frames.c desktop/netsurf.c desktop/cw_helper.c
  desktop/save_complete.c desktop/save_text.c desktop/selection.c desktop/textinput.c
  desktop/gui_factory.c desktop/save_pdf.c desktop/font_haru.c
  frontends/tiny/download.c frontends/tiny/fetch.c frontends/tiny/icons.c
  frontends/tiny/gui.c frontends/tiny/render.c frontends/tiny/schedule.c
  frontends/tiny/ui.c frontends/tiny/wl.c
  content/content.c content/content_factory.c content/dirlist.c content/fetch.c
  content/hlcache.c content/llcache.c content/mimesniff.c content/textsearch.c
  content/urldb.c content/no_backing_store.c
  content/fetchers/curl.c content/fetchers/data.c content/fetchers/file.c
  content/fetchers/about.c content/fetchers/resource.c
  content/handlers/image/image.c content/handlers/image/image_cache.c
  content/handlers/image/bmp.c content/handlers/image/gif.c content/handlers/image/ico.c
  content/handlers/image/jpeg.c content/handlers/image/png.c content/handlers/image/svg.c
  content/handlers/css/css.c content/handlers/css/dump.c content/handlers/css/internal.c
  content/handlers/css/hints.c content/handlers/css/select.c content/handlers/css/utils.c
  content/handlers/javascript/fetcher.c content/handlers/javascript/none/none.c
  content/handlers/html/box_construct.c content/handlers/html/box_inspect.c
  content/handlers/html/box_manipulate.c content/handlers/html/box_normalise.c
  content/handlers/html/box_special.c content/handlers/html/box_textarea.c
  content/handlers/html/css.c content/handlers/html/css_fetcher.c
  content/handlers/html/dom_event.c content/handlers/html/font.c content/handlers/html/form.c
  content/handlers/html/forms.c content/handlers/html/html.c content/handlers/html/imagemap.c
  content/handlers/html/interaction.c content/handlers/html/layout.c content/handlers/html/object.c
  content/handlers/html/redraw.c content/handlers/html/redraw_border.c content/handlers/html/script.c
  content/handlers/html/table.c content/handlers/html/textselection.c
  content/handlers/text/textplain.c
  utils/bloom.c utils/corestrings.c utils/file.c utils/filename.c utils/filepath.c
  utils/hashmap.c utils/hashtable.c utils/idna.c utils/libdom.c utils/log.c
  utils/messages.c utils/nscolour.c utils/nsoption.c utils/punycode.c utils/ssl_certs.c
  utils/talloc.c utils/time.c utils/url.c utils/useragent.c utils/utf8.c utils/utils.c
  utils/http/challenge.c utils/http/generics.c utils/http/primitives.c utils/http/parameter.c
  utils/http/cache-control.c utils/http/content-disposition.c utils/http/content-type.c
  utils/http/strict-transport-security.c utils/http/www-authenticate.c
  utils/nsurl/nsurl.c utils/nsurl/parse.c
"

objs=""
for f in $srcs; do
  if [ -f "$f" ]; then
    obj="$work/objs/${f%.c}.o"
    mkdir -p "$(dirname "$obj")"
    $CC $base_cflags -c "$f" -o "$obj"
    objs="$objs $obj"
  fi
done

for extra in ${EXTRA_OBJS:-} ${SUBLIBS:-}; do
  [ -n "$extra" ] && objs="$objs $extra"
done

if [ -n "$objs" ]; then
  $CC $base_cflags $objs $base_ldflags $libs -o "$out/bin/netsurf"
fi

for asset in \
  "resources/SearchEngines:SearchEngines" \
  "resources/adblock.css:adblock.css" \
  "resources/en/credits.html:credits.html" \
  "resources/default.css:default.css" \
  "resources/favicon.png:favicon.png" \
  "resources/internal.css:internal.css" \
  "resources/en/licence.html:licence.html" \
  "resources/netsurf.png:netsurf.png" \
  "resources/quirks.css:quirks.css" \
  "resources/en/welcome.html:welcome.html"
do
  src_a="${asset%%:*}"
  dst_a="${asset##*:}"
  [ -f "$src_a" ] && cp "$src_a" "$out/share/netsurf/$dst_a"
done

for icon in back forward add remove home reload stop close up down; do
  if [ -f "frontends/tiny/res/icons/${icon}.ff" ]; then
    cp "frontends/tiny/res/icons/${icon}.ff" "$out/share/netsurf/icons/${icon}.ff"
  fi
done
