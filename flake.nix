{
  description = "F-pkgs: reproducible minimal-bootstrap packages for FishX";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/a349d4b3ce421fa2a68b233bf13609665ebf0884";
    f-bootstrap = {
      url = "git+file:///home/omen/Documents/Fshix/F-bootstrap?ref=main";
    };
    neu-nix = {
      url = "git+file:///home/omen/Documents/Fshix/NOT-Fshix/neu-nix";
    };
    perp-src = {
      url = "http://b0llix.net/perp/distfiles/perp-2.07.tar.gz";
      flake = false;
    };
    blake3-c-src = {
      url = "https://github.com/BLAKE3-team/BLAKE3/archive/df610ddc3b93841ffc59a87e3da659a15910eb46.tar.gz";
      flake = false;
    };
    atinout-src = {
      url = "https://downloads.sourceforge.net/atinout/atinout-0.9.1.tar.gz";
      flake = false;
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      neu-nix,
      perp-src,
      blake3-c-src,
      atinout-src,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forSystems =
        f:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = f system;
          }) systems
        );
      optionalInput = name: if builtins.hasAttr name inputs then inputs.${name} else null;
      localOasisSrc =
        rel:
        let
          p = /. + "/home/omen/Documents/Fshix/oasis/pkg/${rel}";
        in
        if builtins.pathExists p then p else null;
      selectedNeuPkgs = [
        "hevel"
        "neuswc"
        "neuwld"
        "neuwm"
        "klatka"
        "neuipc"
        "neumenu"
        "mojito"
        "hst"
        "hack"
        "swiv"
        "wawa"
      ];
      mkForSystem =
        system: extraArgs:
        let
          pkgs = import nixpkgs { inherit system; };
          tamal = import ./nix/tamal {
            inherit system;
            bootstrap-pkgs = pkgs;
          };
          localTcc = /. + "/nix/store/55gf9wr64zc3891fc1p5wrx6ay1clsll-tinycc-musl-unstable-2025-12-03-compiler";
          localMusl = /. + "/nix/store/jzhbfvdalclia97i0d9sdlxj1y3jn20j-musl-1.2.6";
          localTccLib = /. + "/nix/store/zk4iblyjasc10b5z93ppf3b0wxp7cin0-tcc-lib";
          mkdirPkg = /. + "/nix/store/i1gy8r1bfg3z777vihxg6pfdgi272mx1-pkg";
          chmodPkg = /. + "/nix/store/r6n9mldz4nhl413xp7agwb5xp9yw6n9s-pkg";
          utilsPkg = /. + "/nix/store/bgnwrq80pn6h4hbiq21vzhvl83pgqmfq-pkg";
          findPkg = /. + "/nix/store/x75giv11gycprf974iy0v5jzsya70i0z-pkg";
          sortPkg = /. + "/nix/store/63699k06kh5gzhxif872gpvhcbd11fwd-pkg";
          tarPkg = /. + "/nix/store/x3w4l476jqw2rxc665przc7mf3ysc6ma-gnutar-static-1.35";
          gzipPkg = /. + "/nix/store/b1nfy4rbx69rc40f05c0q63bmqyk1mzx-gzip-static-1.14";
        in
        import ./default.nix ({
          inherit system;
          mkPkgArgs = {
            cc = "${localTcc}/bin/tcc";
            ar = "${localTcc}/bin/tcc -ar";
            libcInc = "${localMusl}/include";
            libcLib = "${localMusl}/lib";
            tccLibDir = localTccLib;
            extraPath = [
              "${localTcc}/bin"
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
          perpSrc = perp-src;
          blake3Src = blake3-c-src;
          atinoutSrc = atinout-src;
          sbaseSrc = tamal.sbase or (optionalInput "sbase-src");
          ubaseSrc = tamal.ubase or (optionalInput "ubase-src");
          bearsslSrc = optionalInput "bearssl-src";
          pcreSrc = optionalInput "pcre-src";
          lpegSrc = optionalInput "lpeg-src";
          dnssecRrSrc = localOasisSrc "dnssec-rr/src";
          awkSrc = optionalInput "awk-src";
          fspecSyncSrc = localOasisSrc "fspec-sync/src";
          syslogdSrc = optionalInput "syslogd-src";
          hotplugdSrc = localOasisSrc "hotplugd/src";
          skeletonSrc = localOasisSrc "skeleton";
          veloxSrc = localOasisSrc "velox/src";
          libtlsBearsslSrc = localOasisSrc "libtls-bearssl/src";
          x509certSrc = localOasisSrc "x509cert/src";
          wldSrc = localOasisSrc "wld/src";
          linuxHeadersSrc = optionalInput "linux-headers-src";
          netbsdCursesSrc = optionalInput "netbsd-curses-src";
          libjpegTurboSrc = optionalInput "libjpeg-turbo-src";
          adobeSourceFontsSrc = optionalInput "adobe-source-fonts-src";
          elftoolchainSrc = optionalInput "elftoolchain-src";
          netsurfSrc = optionalInput "netsurf-src";
          terminusFontSrc = optionalInput "terminus-font-src";
          theSilverSearcherSrc = optionalInput "the-silver-searcher-src";
          uBootSrc = optionalInput "u-boot-src";
          usbidsSrc = optionalInput "usbids-src";
          wl9Src = localOasisSrc "wl9/src";
        } // extraArgs);
    in
    {
      lib.mkFPkgs = mkForSystem;

      packages = forSystems (
        system:
        let
          fp = mkForSystem system { };
          pkgs = import nixpkgs { inherit system; };
          neuAll = neu-nix.packages.${system} or { };
          neuSelected = builtins.listToAttrs (
            map (name: {
              inherit name;
              value = neuAll.${name};
            }) (builtins.filter (name: builtins.hasAttr name neuAll) selectedNeuPkgs)
          );
          pkgAttrs = builtins.removeAttrs fp [ "mkPkg" ] // neuSelected;
          activePkgs = builtins.attrValues pkgAttrs;
        in
        pkgAttrs
        // {
          default = pkgs.symlinkJoin {
            name = "f-pkgs-tcc";
            paths = activePkgs;
          };
        }
      );
    };
}
