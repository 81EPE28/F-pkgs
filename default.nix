{
  pkgs ? null,
  bootstrap ? null,
  system ? "x86_64-linux",
}:
let
  sources = import ./lon.nix;
  bootOverride = builtins.getEnv "LON_OVERRIDE_f_bootstrap";
  parentDir = builtins.toString ./..;
  hasLocalBootstrap =
    parentDir != "/nix/store" && builtins.pathExists ../KISS-bootstrap/default.nix;

  bootSrcPath =
    if bootstrap != null then
      bootstrap
    else if bootOverride != "" then
      builtins.path { path = bootOverride; name = "f-bootstrap-override"; }
    else if sources ? f_bootstrap then
      sources.f_bootstrap
    else if hasLocalBootstrap then
      ../KISS-bootstrap
    else
      throw "F-pkgs cannot locate F-bootstrap (set LON_OVERRIDE_f_bootstrap or place ../KISS-bootstrap)";

  bootScope =
    if builtins.isAttrs bootSrcPath && bootSrcPath ? bootSrc then
      bootSrcPath
    else
      import bootSrcPath {
        inherit system;
      };

  boot = bootScope.bootSrc;

  tccCompiler = boot.tinycc-musl.compiler;
  tccLibs = boot.tinycc-musl.libs;
  bootMusl = boot.musl;
  mesccExtra = boot.mescc-tools-extra;
  kaemPkg = boot.kaem;
  gnumakeMusl = boot.gnumake-musl;
  buildTools = [ mesccExtra kaemPkg gnumakeMusl ];
  mkTccPkg = import ./pkgs/mk-tcc-pkg.nix {
    inherit system buildTools;
    tinyccCompiler = tccCompiler;
    tinyccLibs = tccLibs;
    bootMusl = bootMusl;
  };
  sbase = import ./pkgs/sbase.nix { inherit mkTccPkg; };
  mkTccPkgWithSbase = import ./pkgs/mk-tcc-pkg.nix {
    inherit system buildTools;
    tinyccCompiler = tccCompiler;
    tinyccLibs = tccLibs;
    bootMusl = bootMusl;
    sbasePkg = sbase;
  };
in
{
  inherit tccCompiler tccLibs bootMusl mkTccPkg sbase;
  ubase = import ./pkgs/ubase.nix { mkTccPkg = mkTccPkgWithSbase; };
  qbe = import ./pkgs/qbe.nix { mkTccPkg = mkTccPkgWithSbase; };
  cproc = import ./pkgs/cproc.nix { mkTccPkg = mkTccPkgWithSbase; };
  samurai = import ./pkgs/samurai.nix { mkTccPkg = mkTccPkgWithSbase; };
  dash = import ./pkgs/dash.nix { mkTccPkg = mkTccPkgWithSbase; };
  sdhcp = import ./pkgs/sdhcp.nix { mkTccPkg = mkTccPkgWithSbase; };
}
