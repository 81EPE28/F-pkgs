{
  pkgs ? null,
}:
let
  nixPkgs =
    if pkgs != null then
      pkgs
    else
      import (import ./lon.nix).nixpkgs { system = "x86_64-linux"; };
  tccCompiler = nixPkgs.minimal-bootstrap.tinycc-musl.compiler;
  tccLibs = nixPkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = nixPkgs.minimal-bootstrap.musl;
  mkTccPkg = import ./pkgs/mk-tcc-pkg.nix {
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
