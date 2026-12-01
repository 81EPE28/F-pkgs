{ mkTccPkg }:
mkTccPkg {
  pname = "9base";
  version = "6";
  src = builtins.fetchGit {
    url = "https://git.suckless.org/9base";
    rev = "63916da7bd6d73d9a405ce83fc4ca34845667cce";
  };
  configureCmd = ''
    mkdir -p include/linux
    cat <<'H' > include/linux/hdreg.h
#ifndef _LINUX_HDREG_H
#define _LINUX_HDREG_H
#define HDIO_GETGEO 0x0301
struct hd_geometry {
	unsigned char heads;
	unsigned char sectors;
	unsigned short cylinders;
	unsigned long start;
};
#endif
H
    cat <<'H' > include/linux/fs.h
#ifndef _LINUX_FS_H
#define _LINUX_FS_H
#define BLKGETSIZE 0x1260
#define BLKGETSIZE64 0x80081272
#endif
H
  '';
  extraMakeFlags = [
    "PREFIX=$out"
    "MANPREFIX=$out/share/man"
    "CFLAGS=\"-c -std=c99 -Os -I. -Iinclude -Ilib9 -Ilib9/sec -DPLAN9PORT\""
  ];
}
