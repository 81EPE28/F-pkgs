{ stdenvNoCC, fetchurl, tccCompiler, tccLibs, bootMusl }:
let
  ver = "2.07";
  patches = map (f: ./perp-patch + "/${f}") (builtins.sort builtins.lessThan (builtins.attrNames (builtins.readDir ./perp-patch)));
in stdenvNoCC.mkDerivation {
  pname = "perp";
  name = "perp-${ver}";
  inherit ver patches;
  src = fetchurl {
    url = "http://b0llix.net/perp/distfiles/perp-2.07.tar.gz";
    sha256 = "1222fe31c16014d8b2a78416f93ba9f8c31eddbc381adc9021fa5d9764475815";
  };
  nativeBuildInputs = [ tccCompiler ];
  buildInputs = [ bootMusl tccLibs ];
  patchPhase = ''
    runHook prePatch
    for p in $patches; do patch -p1 < "$p"; done
    runHook postPatch
  '';
  buildPhase = ''
    runHook preBuild
    mkdir -p _build
    inc="-I${tccLibs}/include -I${bootMusl}/include"
    crt="${tccLibs}/lib/crt1.o ${tccLibs}/lib/crti.o"
    end="-lc -ltcc1 ${tccLibs}/lib/crtn.o"
    ccfl="-D_GNU_SOURCE -Ilasagna -I_build $inc"
    tcc -nostdlib $inc -L${bootMusl}/lib -L${tccLibs}/lib -static $crt lasagna/outvec/mk_outvec.c $end -o _build/mk_outvec
    tcc -nostdlib $inc -L${bootMusl}/lib -L${tccLibs}/lib -static $crt lasagna/rlimit/mk_rlimit.c $end -o _build/mk_rlimit
    tcc -nostdlib $inc -L${bootMusl}/lib -L${tccLibs}/lib -static $crt lasagna/sysstr/mksysstr.c $end -o _build/mksysstr
    _build/mk_outvec > _build/outvec_STDOUT.h
    _build/mk_rlimit > _build/rlimit_defs.c.in
    _build/mksysstr errno > _build/sysstr_errno.c.in
    _build/mksysstr signo > _build/sysstr_signo.c.in
    objs=""
    for c in $(find lasagna -name '*.c' ! -name 'mk_*.c' ! -name 'mksysstr.c'); do
      o="_build/$(echo "$c" | tr / _).o"
      tcc -c $ccfl "$c" -o "$o" && objs="$objs $o"
    done
    for b in perpctl perpetrate perpboot perphup perpstat perppls perpok runargs runargv0 runchoom rundetach rundeux runenv runfile runlimit runlock runpause runsession runtool runtrap runuid catargs catenv catlimits catuid; do
      s="perp/$b.c"
      [ -f "$s" ] || s="runtools/$b.c"
      [ -f "$s" ] && tcc -nostdlib $ccfl -L${bootMusl}/lib -L${tccLibs}/lib -static $crt "$s" $objs $end -o "_build/$b"
    done
    tcc -nostdlib $ccfl -L${bootMusl}/lib -L${tccLibs}/lib -static $crt perp/perpd.c perp/perpd_conn.c perp/perpd_svdef.c $objs $end -o _build/perpd
    tcc -nostdlib $ccfl -DTINYLOG_ZIP='"/bin/gzip"' -DZIP_EXT='".gz"' -L${bootMusl}/lib -L${tccLibs}/lib -static $crt perp/tinylog.c $objs $end -o _build/tinylog
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    cp _build/* "$out/bin/" 2>/dev/null || true
    rm -f "$out/bin/mk_outvec" "$out/bin/mk_rlimit" "$out/bin/mksysstr" "$out/bin"/*.o "$out/bin"/*.h "$out/bin"/*.in
    runHook postInstall
  '';
}
