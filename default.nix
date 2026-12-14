{ pkgs ? import (import ./nix/tamal { inherit system; }).nixpkgs { inherit system; }, system ? "x86_64-linux" }:
let
  tccCompiler = pkgs.minimal-bootstrap.tinycc-musl.compiler;
  tccLibs = pkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = pkgs.minimal-bootstrap.musl;
  mkTccPkg = import ./pkgs/mk-tcc-pkg.nix {
    tinyccCompiler = tccCompiler;
    tinyccLibs = tccLibs;
    bootMusl = bootMusl;
    buildTools = [ pkgs.gnumake pkgs.gnutar pkgs.gzip pkgs.bzip2 pkgs.xz ];
    inherit system;
  };
in {
  inherit tccCompiler tccLibs bootMusl mkTccPkg;
  sbase = import ./pkgs/sbase.nix { inherit mkTccPkg; };
  sdhcp = pkgs.callPackage ./pkgs/sdhcp.nix { inherit tccCompiler tccLibs bootMusl; };
  sinit = import ./pkgs/sinit.nix { inherit mkTccPkg; gnumake = pkgs.gnumake; };
  perp = pkgs.callPackage ./pkgs/perp.nix { inherit tccCompiler tccLibs bootMusl; };
}
