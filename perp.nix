{
  lib,
  stdenv,
  fetchurl,
  gzipPath ? "/bin/gzip",
}:

let
  oasisRev = "36394f179a74d92a96481980901569ce35e09d7b";
  oasisPatch = name: sha256: fetchurl {
    url = "https://raw.githubusercontent.com/oasislinux/oasis/${oasisRev}/pkg/perp/patch/${name}";
    inherit sha256;
  };
in
stdenv.mkDerivation {
  pname = "perp";
  version = "2.07";

  src = fetchurl {
    url = "http://b0llix.net/perp/distfiles/perp-2.07.tar.gz";
    sha256 = "1222fe31c16014d8b2a78416f93ba9f8c31eddbc381adc9021fa5d9764475815";
  };

  patches = [
    (oasisPatch "0001-tain_now-Use-clock_gettime.patch" "0gfjcgbij8nvfhxxjgdfq9ys62sc6nsjrannmj2sgbc412i6imwn")
    (oasisPatch "0002-perpd-Restore-umask-after-perpd_control_init.patch" "12m9jgmmn0d5y5gs65zcw9l1z4gxsg1hbpzi6xgk0ni9qs7klz2v")
    (oasisPatch "0003-Remove-pointer-arithmetic-on-void.patch" "1q79j4c8rj49ancsbcxzzi7l4l2c8h1sshxsvf8ja8kmyyg3a7jg")
    (oasisPatch "0004-Remove-obsolete-files.patch" "0hc3x91njl57bfhjknnmhcilk7hdnmlgiqhmicgiwmxaksi7wvn9")
    (oasisPatch "0005-Remove-unused-variable.patch" "18vfw5495w7x79nyz1ffzpicipcmipvng4dffpjlirk0flzpf1za")
  ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    mkdir -p build/gen build/objs build/bin

    cflags=(
      -O2 -std=c99 -Wall -Wpedantic
      -Wno-array-parameter -Wno-misleading-indentation
      -D_GNU_SOURCE
      -Ilasagna -Ibuild/gen
    )

    "$CC" "''${cflags[@]}" lasagna/outvec/mk_outvec.c -o build/mk_outvec
    "$CC" "''${cflags[@]}" lasagna/rlimit/mk_rlimit.c -o build/mk_rlimit
    "$CC" "''${cflags[@]}" lasagna/sysstr/mksysstr.c -o build/mksysstr

    ./build/mk_outvec > build/gen/outvec_STDOUT.h
    ./build/mk_rlimit > build/gen/rlimit_defs.c.in
    ./build/mksysstr errno > build/gen/sysstr_errno.c.in
    ./build/mksysstr signo > build/gen/sysstr_signo.c.in

    lib_objs=()
    while IFS= read -r -d "" src_file; do
      obj="build/objs/''${src_file%.c}.o"
      mkdir -p "$(dirname "$obj")"
      "$CC" "''${cflags[@]}" -c "$src_file" -o "$obj"
      lib_objs+=("$obj")
    done < <(find lasagna -name '*.c' ! -name 'mk_*.c' ! -name 'mksysstr.c' -print0)

    "$AR" rcs build/libasagna.a "''${lib_objs[@]}"

    "$CC" "''${cflags[@]}" \
      perp/perpd.c perp/perpd_conn.c perp/perpd_svdef.c \
      build/libasagna.a -o build/bin/perpd

    for cmd in perpboot perpctl perphup perpls perpok perpstat; do
      "$CC" "''${cflags[@]}" "perp/$cmd.c" build/libasagna.a -o "build/bin/$cmd"
    done

    "$CC" "''${cflags[@]}" \
      -DTINYLOG_ZIP="\"${gzipPath}\"" \
      -DZIP_EXT="\".gz\"" \
      perp/tinylog.c build/libasagna.a -o build/bin/tinylog

    for tool in \
      runargs runargv0 runchoom rundetach rundeux runenv \
      runfile runlimit runlock runpause runsession runtool \
      runtrap runuid catargs catenv catlimits catuid; do
      "$CC" "''${cflags[@]}" "runtools/$tool.c" build/libasagna.a -o "build/bin/$tool"
    done

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/share/man/man5" "$out/share/man/man8"
    install -m 755 build/bin/* "$out/bin/"
    install -m 644 perp/man/*.5 "$out/share/man/man5/"
    install -m 644 perp/man/*.8 runtools/man/*.8 "$out/share/man/man8/"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Persistent process supervisor and service management utilities";
    homepage = "http://b0llix.net/perp/";
    license = licenses.bsd2;
    platforms = platforms.linux;
  };
}

