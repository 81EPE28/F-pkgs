{
  pkgs ? import (import ./lon.nix).nixpkgs { system = "x86_64-linux"; },
}:
let
  muslPkgs = pkgs.pkgsMusl;
in
{
  tccCompiler = pkgs.minimal-bootstrap.tinycc-musl.compiler;
  tccLibs = pkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = pkgs.minimal-bootstrap.musl;
  sbase = muslPkgs.callPackage ./pkgs/sbase.nix { };
}
