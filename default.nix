{ pkgs ? null, system ? (if pkgs != null then pkgs.stdenv.hostPlatform.system else "x86_64-linux"), bootSrc ? null, ... }:
let
  lonPath = ./lon.nix;
  lonSources = if builtins.pathExists lonPath then import lonPath else { };
  bootSrcPath =
    if bootSrc != null then bootSrc
    else if lonSources ? kiss_bootstrap then lonSources.kiss_bootstrap
    else if lonSources ? f_bootstrap then lonSources.f_bootstrap
    else /home/omen/Documents/KISS-bootstrap;
  bootScope = if builtins.isAttrs bootSrcPath && bootSrcPath ? bootSrc then bootSrcPath else import bootSrcPath { inherit system; };
  boot = bootScope.bootSrc;
  tccCompiler = boot.tinycc-musl.compiler;
  tccLibs = boot.tinycc-musl.libs;
  bootMusl = boot.musl;
  mesccExtra = boot.mescc-tools-extra;
  kaemPkg = boot.kaem;
  pdpmake = import ./pkgs/pdpmake.nix { inherit system bootMusl mesccExtra; tinyccCompiler = tccCompiler; tinyccLibs = tccLibs; };
  buildTools = [ mesccExtra kaemPkg pdpmake ];
  mkTccPkg = import ./pkgs/mk-tcc-pkg.nix { inherit system buildTools bootMusl; tinyccCompiler = tccCompiler; tinyccLibs = tccLibs; };
  sbase = import ./pkgs/sbase.nix { inherit mkTccPkg; };
  mkTccPkgWithSbase = import ./pkgs/mk-tcc-pkg.nix { inherit system buildTools bootMusl; tinyccCompiler = tccCompiler; tinyccLibs = tccLibs; sbasePkg = sbase; };
in
{
  inherit tccCompiler tccLibs bootMusl pdpmake mkTccPkg sbase;
  ninebase = import ./pkgs/ninebase.nix { mkTccPkg = mkTccPkgWithSbase; };
  ubase = import ./pkgs/ubase.nix { mkTccPkg = mkTccPkgWithSbase; };
  qbe = import ./pkgs/qbe.nix { mkTccPkg = mkTccPkgWithSbase; };
  cproc = import ./pkgs/cproc.nix { mkTccPkg = mkTccPkgWithSbase; };
  samurai = import ./pkgs/samurai.nix { mkTccPkg = mkTccPkgWithSbase; };
  mrsh = import ./pkgs/mrsh.nix { mkTccPkg = mkTccPkgWithSbase; };
  sdhcp = import ./pkgs/sdhcp.nix { mkTccPkg = mkTccPkgWithSbase; };
}
