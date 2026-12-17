#!/usr/bin/env sh
set -eu

: "${CC:?CC is required}"
: "${AR:?AR is required}"
: "${OUT:?OUT is required}"

if [ -f config.mk ]; then
  sed -i 's/-Wall//g; s/-Wextra//g; s/-pedantic//g; s/-Werror//g' config.mk
fi

CPPFLAGS="${CPPFLAGS:-} ${LIBC_INC:+-I$LIBC_INC}"
CFLAGS="${CFLAGS:-} -O2"
LDFLAGS="${LDFLAGS:-} ${LIBC_LIB:+-L$LIBC_LIB} -static"

make \
  PREFIX="$OUT" \
  CC="$CC" \
  AR="$AR" \
  CPPFLAGS="$CPPFLAGS" \
  CFLAGS="$CFLAGS" \
  LDFLAGS="$LDFLAGS" \
  -j"${NIX_BUILD_CORES:-1}"

make \
  PREFIX="$OUT" \
  CC="$CC" \
  AR="$AR" \
  CPPFLAGS="$CPPFLAGS" \
  CFLAGS="$CFLAGS" \
  LDFLAGS="$LDFLAGS" \
  install
