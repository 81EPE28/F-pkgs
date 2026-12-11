{ pkgs ? import (import ./lon.nix).nixpkgs { inherit system; }, system ? "x86_64-linux" }:
let
  muslPkgs = pkgs.pkgsMusl;
  tccCompiler = pkgs.minimal-bootstrap.tinycc-musl.compiler;
  tccLibs = pkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = pkgs.minimal-bootstrap.musl;
in {
  tccCompiler = tccCompiler;
  tccLibs = tccLibs;
  bootMusl = bootMusl;
  sbase = muslPkgs.callPackage ./pkgs/sbase.nix { };
  sdhcp = pkgs.callPackage ./pkgs/sdhcp.nix { inherit tccCompiler tccLibs bootMusl; };
}
