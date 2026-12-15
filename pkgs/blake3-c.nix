{ lib, stdenv, fetchgit }:

stdenv.mkDerivation {
  pname = "blake3-c";
  version = "1.8.2";

  src = fetchgit {
    url = "https://github.com/BLAKE3-team/BLAKE3.git";
    rev = "df610ddc3b93841ffc59a87e3da659a15910eb46";
    hash = "sha256-IABVErXWYQFXZcwsFKfQhm3ox7UZUcW5uzVrGwsSp94=";
  };

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    local c_dir="c"
    local objs=()
    local simd_flags=()

    ${if stdenv.hostPlatform.isx86_64 then ''
      for s in \
        blake3_sse2_x86-64_unix.S \
        blake3_sse41_x86-64_unix.S \
        blake3_avx2_x86-64_unix.S \
        blake3_avx512_x86-64_unix.S
      do
        if [ -f "$c_dir/$s" ]; then
          cc -O3 -fPIC -c "$c_dir/$s" -o "''${s%.S}.o"
          objs+=("''${s%.S}.o")
        fi
      done
    '' else ''
      simd_flags=(-DBLAKE3_NO_SSE2 -DBLAKE3_NO_SSE41 -DBLAKE3_NO_AVX2 -DBLAKE3_NO_AVX512)
    ''}

    for f in blake3.c blake3_dispatch.c blake3_portable.c; do
      cc -std=c99 -O3 -fPIC "''${simd_flags[@]}" -I"$c_dir" -c "$c_dir/$f" -o "''${f%.c}.o"
      objs+=("''${f%.c}.o")
    done

    ar rcs libblake3.a "''${objs[@]}"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/include" "$out/lib"
    install -m 644 c/blake3.h "$out/include/blake3.h"
    install -m 644 libblake3.a "$out/lib/libblake3.a"
    runHook postInstall
  '';
}
