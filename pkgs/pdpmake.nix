{ tinyccCompiler, tinyccLibs, bootMusl, system ? "x86_64-linux" }:
let src = builtins.fetchurl { url = "https://frippery.org/make/pdpmake-2.0.4.tgz"; sha256 = "0gy12jp3qyqwn6ss0x9smh14k1hilnhbglvn3mcn1wzdai6jj6by"; };
in builtins.derivation {
  name = "pdpmake-2.0.4"; inherit system src; builder = "/bin/sh";
  args = [ "-c" "set -e; printf '#include <sys/stat.h>\n#include <unistd.h>\nint main(int c,char**v){if(c>1&&v[1][0]==\"l\"){if(c>=4)return symlink(v[2],v[3]);return 1;}for(int i=1;i<c;i++)mkdir(v[i],0755);return 0;}\n' > helper.c; \"/bin/tcc\" -static -B\"/lib\" -I\"/include\" -L\"/lib\" -o helper helper.c; ./helper work \"$out\" \"$out/bin\"; gzip -dc \"$src\" | tar -xf - -C work; cd work/pdpmake-*; \"/bin/tcc\" -static -B\"/lib\" -I\"/include\" -L\"/lib\" -std=c99 -Os -o \"$out/bin/make\" *.c; ../../helper link make \"$out/bin/pdpmake\"" ];
}
