{
  stdenvNoCC,
  fetchurl,
  tccCompiler,
  tccLibs,
  bootMusl,
}:
stdenvNoCC.mkDerivation {
  pname = "sdhcp";
  version = "0.1";

  src = fetchurl {
    url = "https://dl.2f30.org/releases/sdhcp-0.1.tar.gz";
    hash = "sha256-COQ/PVQPYrqbSnJ3T+45B02B8nKVXITdKD2Puu9E3u0=";
  };

  nativeBuildInputs = [ tccCompiler ];
  buildInputs = [ bootMusl tccLibs ];

  buildPhase = ''
    runHook preBuild
    tcc -nostdlib \
      -I${tccLibs}/include -I${bootMusl}/include \
      -L${tccLibs}/lib -L${bootMusl}/lib \
      -static \
      ${tccLibs}/lib/crt1.o ${tccLibs}/lib/crti.o \
      sdhcp.c util/*.c \
      -lc -ltcc1 \
      ${tccLibs}/lib/crtn.o \
      -o sdhcp
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    cp sdhcp "$out/bin/sdhcp"
    runHook postInstall
  '';
}
