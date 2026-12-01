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
    cat <<'M' > run-make.sh
#!/bin/sh
exec make "$@" 'CFLAGS=-c -std=c99 -Os -I. -I.. -Iinclude -I../include -Ilib9 -I../lib9 -Ilib9/sec -I../lib9/sec -DPLAN9PORT'
M
    chmod 755 run-make.sh
  '';
  makeCmd = "./run-make.sh";
  extraMakeFlags = [
    "PREFIX=$out"
    "MANPREFIX=$out/share/man"
  ];
}
