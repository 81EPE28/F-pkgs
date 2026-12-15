{
sources ? import ../FishX/nix/tamal/default.nix { },
tcc ? /nix/store/55gf9wr64zc3891fc1p5wrx6ay1clsll-tinycc-musl-unstable-2025-12-03-compiler,
musl ? /nix/store/jzhbfvdalclia97i0d9sdlxj1y3jn20j-musl-1.2.6,
tccLibDir ? (/. + "/nix/store/zk4iblyjasc10b5z93ppf3b0wxp7cin0-tcc-lib"),
mkdirPkg ? (/. + "/nix/store/i1gy8r1bfg3z777vihxg6pfdgi272mx1-pkg"),
chmodPkg ? (/. + "/nix/store/r6n9mldz4nhl413xp7agwb5xp9yw6n9s-pkg"),
utilsPkg ? (/. + "/nix/store/bgnwrq80pn6h4hbiq21vzhvl83pgqmfq-pkg"),
findPkg ? (/. + "/nix/store/x75giv11gycprf974iy0v5jzsya70i0z-pkg"),
sortPkg ? (/. + "/nix/store/63699k06kh5gzhxif872gpvhcbd11fwd-pkg"),
tarPkg ? (/. + "/nix/store/x3w4l476jqw2rxc665przc7mf3ysc6ma-gnutar-static-1.35"),
gzipPkg ? (/. + "/nix/store/b1nfy4rbx69rc40f05c0q63bmqyk1mzx-gzip-static-1.14"),
}:
import ./default.nix {
mkPkgArgs = {
cc = "${tcc}/bin/tcc";
ar = "${tcc}/bin/tcc -ar";
libcInc = "${musl}/include";
libcLib = "${musl}/lib";
inherit tccLibDir;
extraPath = [
  "${tcc}/bin"
  "${mkdirPkg}/bin"
  "${chmodPkg}/bin"
  "${utilsPkg}/bin"
  "${findPkg}/bin"
  "${sortPkg}/bin"
  "${tarPkg}/bin"
  "${gzipPkg}/bin"
];
static = true;
};
perpSrc = sources.perp;
blake3Src = sources.blake3_c;
atinoutSrc = sources.atinout;
}
