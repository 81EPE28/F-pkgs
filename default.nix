{
  system ? builtins.currentSystem,
  mkPkgArgs ? { },
  perpSrc,
  perpPatches ? [ ],
  blake3Src,
  atinoutSrc ? null,
  atinoutPatches ? [ ],
  sbaseSrc ? null,
  sbasePatches ? [ ],
  ubaseSrc ? null,
  ubasePatches ? [ ],
  bearsslSrc ? null,
  bearsslPatches ? [ ],
  pcreSrc ? null,
  pcrePatches ? [ ],
  lpegSrc ? null,
  lpegPatches ? [ ],
  dnssecRrSrc ? null,
  dnssecRrPatches ? [ ],
  awkSrc ? null,
  awkPatches ? [ ],
  fspecSyncSrc ? null,
  fspecSyncPatches ? [ ],
  syslogdSrc ? null,
  syslogdPatches ? [ ],
  hotplugdSrc ? null,
  hotplugdPatches ? [ ],
  skeletonSrc ? null,
  skeletonPatches ? [ ],
  veloxSrc ? null,
  veloxPatches ? [ ],
  libtlsBearsslSrc ? null,
  libtlsBearsslPatches ? [ ],
  x509certSrc ? null,
  x509certPatches ? [ ],
  wldSrc ? null,
  wldPatches ? [ ],
  linuxHeadersSrc ? null,
  linuxHeadersPatches ? [ ],
  netbsdCursesSrc ? null,
  netbsdCursesPatches ? [ ],
  libjpegTurboSrc ? null,
  libjpegTurboPatches ? [ ],
  adobeSourceFontsSrc ? null,
  adobeSourceFontsPatches ? [ ],
  elftoolchainSrc ? null,
  elftoolchainPatches ? [ ],
  netsurfSrc ? null,
  netsurfPatches ? [ ],
  terminusFontSrc ? null,
  terminusFontPatches ? [ ],
  theSilverSearcherSrc ? null,
  theSilverSearcherPatches ? [ ],
  uBootSrc ? null,
  uBootPatches ? [ ],
  usbidsSrc ? null,
  usbidsPatches ? [ ],
  wl9Src ? null,
  wl9Patches ? [ ],
}:
let
  mkPkg = import ./pkgs/mk-pkg.nix ({ inherit system; } // mkPkgArgs);
in {
  inherit mkPkg;

  perp = mkPkg {
    pname = "perp";
    version = "2.07";
    src = perpSrc;
    patches = perpPatches;
    buildScript = ./pkgs/perp/build.sh;
  };

  blake3-c = mkPkg {
    pname = "blake3-c";
    version = "1.8.2";
    src = blake3Src;
    buildScript = ./pkgs/blake3-c/build.sh;
  };
} // (if atinoutSrc != null then {
  atinout = mkPkg {
    pname = "atinout";
    version = "0.9.1";
    src = atinoutSrc;
    patches = atinoutPatches;
    buildScript = ./pkgs/atinout/build.sh;
  };
} else { }) // (if sbaseSrc != null then {
  sbase = mkPkg {
    pname = "sbase";
    version = "unstable";
    src = sbaseSrc;
    patches = sbasePatches;
    buildScript = ./pkgs/sbase/build.sh;
  };
} else { }) // (if ubaseSrc != null then {
  ubase = mkPkg {
    pname = "ubase";
    version = "unstable";
    src = ubaseSrc;
    patches = ubasePatches;
    buildScript = ./pkgs/ubase/build.sh;
  };
} else { }) // (if bearsslSrc != null then {
  bearssl = mkPkg {
    pname = "bearssl";
    version = "0.6-39-g7bea48e";
    src = bearsslSrc;
    patches = bearsslPatches;
    buildScript = ./pkgs/bearssl/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-Wall -D BR_RDRAND=0 -D BR_USE_GETENTROPY";
    };
  };
} else { }) // (if pcreSrc != null then {
  pcre = mkPkg {
    pname = "pcre";
    version = "8.45";
    src = pcreSrc;
    patches = pcrePatches;
    buildScript = ./pkgs/pcre/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-D HAVE_CONFIG_H";
    };
  };
} else { }) // (if lpegSrc != null then {
  lpeg = mkPkg {
    pname = "lpeg";
    version = "1.1.0";
    src = lpegSrc;
    patches = lpegPatches;
    buildScript = ./pkgs/lpeg/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c99 -Wall -Wpedantic -D NDEBUG";
    };
  };
} else { }) // (if dnssecRrSrc != null then {
  dnssec-rr = mkPkg {
    pname = "dnssec-rr";
    version = "1c9796ac0b00d786a86dfcb4bd3f5e310e75b324";
    src = dnssecRrSrc;
    patches = dnssecRrPatches;
    buildScript = ./pkgs/dnssec-rr/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -D _POSIX_C_SOURCE=200809L";
    };
  };
} else { }) // (if awkSrc != null then {
  awk = mkPkg {
    pname = "awk";
    version = "72e9b56caddb4a6f8d1405315a5183c26b8650a4";
    src = awkSrc;
    patches = awkPatches;
    buildScript = ./pkgs/awk/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -D _XOPEN_SOURCE=700";
    };
  };
} else { }) // (if fspecSyncSrc != null then {
  fspec-sync = mkPkg {
    pname = "fspec-sync";
    version = "a79592936c865e001ac3003dddc5f60f0bada97e";
    src = fspecSyncSrc;
    patches = fspecSyncPatches;
    buildScript = ./pkgs/fspec-sync/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c99 -Wall -Wpedantic -Wno-maybe-uninitialized";
    };
  };
} else { }) // (if syslogdSrc != null then {
  syslogd = mkPkg {
    pname = "syslogd";
    version = "4f40184d8ada98fb61d821d1a1bcf9ebd68d1f66";
    src = syslogdSrc;
    patches = syslogdPatches;
    buildScript = ./pkgs/syslogd/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c11 -Wall -Wextra -Wpedantic";
    };
  };
} else { }) // (if hotplugdSrc != null then {
  hotplugd = mkPkg {
    pname = "hotplugd";
    version = "git";
    src = hotplugdSrc;
    patches = hotplugdPatches;
    buildScript = ./pkgs/hotplugd/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c11 -Wall -Wextra -Wpedantic";
    };
  };
} else { }) // (if skeletonSrc != null then {
  skeleton = mkPkg {
    pname = "skeleton";
    version = "git";
    src = skeletonSrc;
    patches = skeletonPatches;
    buildScript = ./pkgs/skeleton/build.sh;
  };
} else { }) // (if veloxSrc != null then {
  velox = mkPkg {
    pname = "velox";
    version = "git";
    src = veloxSrc;
    patches = veloxPatches;
    buildScript = ./pkgs/velox/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-I.";
    };
  };
} else { }) // (if libtlsBearsslSrc != null then {
  libtls-bearssl = mkPkg {
    pname = "libtls-bearssl";
    version = "9cf87946fb300fb0c534338cb8a6ad36741fe8fb";
    src = libtlsBearsslSrc;
    patches = libtlsBearsslPatches;
    buildScript = ./pkgs/libtls-bearssl/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -D _DEFAULT_SOURCE -D LIBRESSL_INTERNAL";
    };
  };
} else { }) // (if x509certSrc != null then {
  x509cert = mkPkg {
    pname = "x509cert";
    version = "f25cb85dc71dce619c3fbb9e4aa28e3e9beba1ff";
    src = x509certSrc;
    patches = x509certPatches;
    buildScript = ./pkgs/x509cert/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c99 -Wall -Wpedantic";
    };
  };
} else { }) // (if wldSrc != null then {
  wld = mkPkg {
    pname = "wld";
    version = "3fe15e769cf81784215c003b18438184083af8ce";
    src = wldSrc;
    patches = wldPatches;
    buildScript = ./pkgs/wld/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-D WITH_WAYLAND_SHM -D WITH_WAYLAND_DRM";
    };
  };
} else { }) // (if linuxHeadersSrc != null then {
  linux-headers = mkPkg {
    pname = "linux-headers";
    version = "7.0";
    src = linuxHeadersSrc;
    patches = linuxHeadersPatches;
    buildScript = ./pkgs/linux-headers/build.sh;
  };
} else { }) // (if netbsdCursesSrc != null then {
  netbsd-curses = mkPkg {
    pname = "netbsd-curses";
    version = "5b78297a1276a7d64c3be78d1e54251a1203a44a";
    src = netbsdCursesSrc;
    patches = netbsdCursesPatches;
    buildScript = ./pkgs/netbsd-curses/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-Wall -Wpedantic -D _XOPEN_SOURCE=700 -D TERMINFO_DB";
    };
  };
} else { }) // (if libjpegTurboSrc != null then {
  libjpeg-turbo = mkPkg {
    pname = "libjpeg-turbo";
    version = "10ba6ed3365615ed5c2995fe2d240cb2d5000173";
    src = libjpegTurboSrc;
    patches = libjpegTurboPatches;
    buildScript = ./pkgs/libjpeg-turbo/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c99 -Wall";
    };
  };
} else { }) // (if adobeSourceFontsSrc != null then {
  adobe-source-fonts = mkPkg {
    pname = "adobe-source-fonts";
    version = "2.038R-ro/1.058R-it/1.018R-var";
    src = adobeSourceFontsSrc;
    patches = adobeSourceFontsPatches;
    buildScript = ./pkgs/adobe-source-fonts/build.sh;
  };
} else { }) // (if elftoolchainSrc != null then {
  elftoolchain = mkPkg {
    pname = "elftoolchain";
    version = "f7e9afc6f9ad0d84ea73b4659c5d6d13275d2306";
    src = elftoolchainSrc;
    patches = elftoolchainPatches;
    buildScript = ./pkgs/elftoolchain/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-Wall -Wpedantic";
    };
  };
} else { }) // (if netsurfSrc != null then {
  netsurf = mkPkg {
    pname = "netsurf";
    version = "738224c993623c36ac0e6d9548aa18c241a12e02";
    src = netsurfSrc;
    patches = netsurfPatches;
    buildScript = ./pkgs/netsurf/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-D NDEBUG";
    };
  };
} else { }) // (if terminusFontSrc != null then {
  terminus-font = mkPkg {
    pname = "terminus-font";
    version = "4.49.1";
    src = terminusFontSrc;
    patches = terminusFontPatches;
    buildScript = ./pkgs/terminus-font/build.sh;
  };
} else { }) // (if theSilverSearcherSrc != null then {
  the_silver_searcher = mkPkg {
    pname = "the_silver_searcher";
    version = "520ff29c528503668020c8cbedb5b03bccf4c7e0";
    src = theSilverSearcherSrc;
    patches = theSilverSearcherPatches;
    buildScript = ./pkgs/the_silver_searcher/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-D _GNU_SOURCE";
    };
  };
} else { }) // (if uBootSrc != null then {
  u-boot = mkPkg {
    pname = "u-boot";
    version = "2021.04";
    src = uBootSrc;
    patches = uBootPatches;
    buildScript = ./pkgs/u-boot/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-D USE_HOSTCC";
    };
  };
} else { }) // (if usbidsSrc != null then {
  usbids = mkPkg {
    pname = "usbids";
    version = "075e753cd7d7784f597b998f97c056bbc3472f9b";
    src = usbidsSrc;
    patches = usbidsPatches;
    buildScript = ./pkgs/usbids/build.sh;
  };
} else { }) // (if wl9Src != null then {
  wl9 = mkPkg {
    pname = "wl9";
    version = "de70033524ef21dd01bde1d5d66a4679c8f34311";
    src = wl9Src;
    patches = wl9Patches;
    buildScript = ./pkgs/wl9/build.sh;
    extraEnv = {
      OASIS_CFLAGS = "-std=c11 -Wall -Wpedantic -Wno-parentheses";
    };
  };
} else { })
