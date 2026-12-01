{
  pkgs ? null,
  system ? "x86_64-linux",
}:
let
  nixPkgs =
    if pkgs != null then
      pkgs
    else
      import (import ./lon.nix).nixpkgs { inherit system; };
  tccCompiler = nixPkgs.minimal-bootstrap.tinycc-musl.compiler;
  tccLibs = nixPkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = nixPkgs.minimal-bootstrap.musl;
  buildTools = with nixPkgs.minimal-bootstrap; [
    coreutils-musl
    gnumake-musl
    gnutar-musl
    gnused
    gawk
    findutils
    gnugrep
    gzip
    bzip2
    xz
  ];
  mkTccPkg = import ./pkgs/mk-tcc-pkg.nix {
    inherit system buildTools;
    tinyccCompiler = tccCompiler;
    tinyccLibs = tccLibs;
    bootMusl = bootMusl;
  };
in
{
  inherit tccCompiler tccLibs bootMusl mkTccPkg;
  sbase = import ./pkgs/sbase.nix { inherit mkTccPkg; };
  ubase = import ./pkgs/ubase.nix { inherit mkTccPkg; };
  qbe = import ./pkgs/qbe.nix { inherit mkTccPkg; };
  cproc = import ./pkgs/cproc.nix { inherit mkTccPkg; };
  samurai = import ./pkgs/samurai.nix { inherit mkTccPkg; };
  dash = import ./pkgs/dash.nix { inherit mkTccPkg; };
}
