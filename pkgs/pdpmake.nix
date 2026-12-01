{ tinyccCompiler, tinyccLibs, bootMusl, mesccExtra, system ? "x86_64-linux" }:
let
  src = builtins.fetchTarball {
    url = "https://github.com/rmyorston/pdpmake/archive/refs/tags/2.0.4.tar.gz";
    sha256 = "sha256-ivRXZxm9RAWSmNfiV7BhVzVFsBKuMMpKjub8ADinYyc=";
  };
in
builtins.derivation {
  name = "pdpmake-2.0.4";
  inherit system src;
  builder = "/bin/sh";
  args = [
    "-c"
    ''
      set -e
      "${mesccExtra}/bin/mkdir" -p "$out/bin"
      "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" -std=c99 -Os -o "$out/bin/make" "$src"/*.c
    ''
  ];
}
