{
  pkgs ? null,
  bootstrap ? null,
  system ? "x86_64-linux",
}:
let
  sources = import ./lon.nix;
  nixPkgs =
    if pkgs != null then
      pkgs
    else
      import sources.nixpkgs { inherit system; };

  bootOverride = builtins.getEnv "LON_OVERRIDE_f_bootstrap";
  parentDir = builtins.toString ./..;
  hasLocalBootstrap =
    parentDir != "/nix/store" && builtins.pathExists ../F-bootstrap/default.nix;

  bootSrcPath =
    if bootstrap != null then
      bootstrap
    else if bootOverride != "" then
      builtins.path { path = bootOverride; name = "f-bootstrap-override"; }
    else if sources ? f_bootstrap then
      sources.f_bootstrap
    else if hasLocalBootstrap then
      ../F-bootstrap
    else
      throw "F-pkgs cannot locate F-bootstrap (set LON_OVERRIDE_f_bootstrap or place ../F-bootstrap)";

  bootScope =
    if builtins.isAttrs bootSrcPath && bootSrcPath ? bootSrc then
      bootSrcPath
    else
      import bootSrcPath {
        pkgs = nixPkgs;
        inherit system;
      };

  boot = bootScope.bootSrc;

  tccCompiler = boot.tinycc-musl.compiler;
  tccLibs = boot.tinycc-musl.libs;
  bootMusl = boot.musl;
  buildTools = with boot; [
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
