{ stdenvNoCC, fetchurl, tccCompiler, tccLibs, bootMusl }:
stdenvNoCC.mkDerivation {
  pname = "sdhcp";
  version = "0.1";
  src = fetchurl {
    url = "https://dl.2f30.org/releases/sdhcp-0.1.tar.gz";
    hash = "sha256-COQ/PVQPYrqbSnJ3T+45B02B8nKVXITdKD2Puu9E3u0=";
  };
  nativeBuildInputs = [ tccCompiler ];
  buildInputs = [ bootMusl tccLibs ];
  buildPhase = "tcc -B/lib -B/lib/tcc -I/include -I/include -L/lib -L/lib -static -o sdhcp sdhcp.c util/*.c";
  installPhase = "mkdir -p $out/bin && cp sdhcp $out/bin/sdhcp";
}
