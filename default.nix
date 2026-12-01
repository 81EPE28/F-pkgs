{
  pkgs ? import (import ./lon.nix).nixpkgs { system = "x86_64-linux"; },
}:
let
  tccCompiler = pkgs.minimal-bootstrap.tinycc-musl.compiler;
  tccLibs = pkgs.minimal-bootstrap.tinycc-musl.libs;
  bootMusl = pkgs.minimal-bootstrap.musl;
  mkTccPkg = import ./pkgs/mk-tcc-pkg.nix {
    inherit (pkgs) stdenvNoCC;
    tinyccCompiler = tccCompiler;
    tinyccLibs = tccLibs;
    inherit bootMusl;
  };
in
{
  inherit tccCompiler tccLibs bootMusl;
  dash = mkTccPkg {
    pname = "dash";
    version = "0.5.13.5";
    src = pkgs.fetchurl {
      url = "http://gondor.apana.org.au/~herbert/dash/files/dash-0.5.13.5.tar.gz";
      hash = "sha256-QAkBAaKkkfE+kB09SOkEFPJmNGKLm//zX/VANjwien0=";
    };
    configureCmd = ''
      ./configure --prefix="$out" --without-libedit
    '';
    extraMakeFlags = [ "PREFIX=$out" ];
  };
  sbase = mkTccPkg {
    pname = "sbase";
    version = "0-unstable-2025-09-19";
    src = pkgs.fetchgit {
      url = "git://git.suckless.org/sbase";
      rev = "055cc1ae1b3a13c3d8f25af0a4a3316590efcd48";
      hash = "sha256-brL6NL3xv0ZrAO9hWJRr1wQy6//UzwoF0Hxreqzar50=";
    };
  };
  ubase = import ./pkgs/ubase.nix {
    inherit mkTccPkg;
    inherit (pkgs) fetchgit;
  };
  qbe = import ./pkgs/qbe.nix {
    inherit mkTccPkg;
    inherit (pkgs) fetchgit;
  };
  cproc = import ./pkgs/cproc.nix {
    inherit mkTccPkg;
    inherit (pkgs) fetchgit;
  };
  samurai = import ./pkgs/samurai.nix {
    inherit mkTccPkg;
    inherit (pkgs) fetchgit;
  };
}
