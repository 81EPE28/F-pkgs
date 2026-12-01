{ tinyccCompiler, tinyccLibs, bootMusl, mesccExtra, system ? "x86_64-linux" }:
let src = builtins.fetchurl { url = "https://frippery.org/make/pdpmake-2.0.4.tgz"; sha256 = "0gy12jp3qyqwn6ss0x9smh14k1hilnhbglvn3mcn1wzdai6jj6by"; };
in builtins.derivation {
  name = "pdpmake-2.0.4"; inherit system src; builder = "/bin/sh";
  args = [ "-c" "set -e; export PATH=\"/bin:$PATH\"; mkdir -p work \"$out/bin\"; gzip -dc \"$src\" | tar -xf - -C work; cd work/pdpmake-*; \"/bin/tcc\" -static -B\"/lib\" -I\"/include\" -L\"/lib\" -std=c99 -Os -o \"$out/bin/make\" *.c; ln -s make \"$out/bin/pdpmake\"" ];
}
