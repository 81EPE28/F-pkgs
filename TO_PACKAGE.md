# To Package (`F-pkgs`)

Packages needed for a GNU/glibc-free Finix ecosystem (`tcc` + `musl` static builds via `mkTccPkg`) that are **not yet** in `F-pkgs/pkgs/` (which already has `9base`, `cproc`, `mrsh`, `qbe`, `samurai`, `sbase`, `sdhcp`, and `ubase`).

> **Note:** Entries marked *In `nixpkgs` (`stdenv`)* exist in upstream `nixpkgs`, but evaluating them there pulls GCC/glibc `stdenv` — packaging them in `F-pkgs` keeps the pure `tcc` + `musl` closure.

## 1. Bootstrap & Build Chain (Highest Priority — Replaces GNU Build Tools)

| Package | Replaces | Upstream URL | `nixpkgs` Status |
| :--- | :--- | :--- | :--- |
| **`pdpmake`** | `gnumake` | https://github.com/rmyorston/pdpmake (tarballs: https://frippery.org/make/) | In `nixpkgs` (`stdenv`) |
| **`bmake`** | `gnumake` (BSD Makefiles) | https://www.crufty.net/help/sjg/bmake.html | In `nixpkgs` (`stdenv`) |
| **`openbsd-patch`** (or minimal `patch.c`) | `gnupatch` | https://github.com/openbsd/src/tree/master/usr.bin/patch | Not standalone in `nixpkgs` |
| **`wak`** (or `nawk` / One True Awk) | `gawk` | https://github.com/raygard/wak / https://github.com/onetrueawk/awk | `nawk` in `nixpkgs` (`stdenv`) |
| **`byacc`** | `bison` | https://invisible-island.net/byacc/ / https://github.com/grandseiken/byacc | In `nixpkgs` (`stdenv`) |
| **`pigz`** | `gzip` | https://github.com/madler/pigz | In `nixpkgs` (`stdenv`) |
| **`xz-embedded`** / **`lzip`** | `xz` / heavy compression | https://tukaani.org/xz/embedded.html / https://www.nongnu.org/lzip/lzip.html | `lzip` in `nixpkgs` (`stdenv`) |
| **`u-config`** / **`pkgconf`** | GLib `pkg-config` | https://github.com/skeeto/u-config / https://github.com/pkgconf/pkgconf | In `nixpkgs` (`stdenv`) |

## 2. Init, Service Supervision, Device & Privilege Management

| Package | Replaces | Upstream URL | `nixpkgs` Status |
| :--- | :--- | :--- | :--- |
| **`sinit`** | `systemd` / `SysVinit` PID 1 | https://git.suckless.org/sinit/ | In `nixpkgs` (`stdenv`) |
| **`finit`** | `systemd` / `OpenRC` | https://github.com/finit-project/finit | Not in `nixpkgs` |
| **`perp`** | service supervisor | http://b0llix.net/perp/ (mirror: https://github.com/wereHamster/perp) | Not in `nixpkgs` |
| **`smdev`** | `udev` / `eudev` | https://git.2f30.org/smdev/ | Not in `nixpkgs` |
| **`nldev`** | netlink device helper | https://git.r-36.net/nldev/ | Not in `nixpkgs` |
| **`doas`** (`opendoas`) | `sudo` / `polkit` | https://github.com/Duncaen/OpenDoas | In `nixpkgs` (`stdenv`) |
| **`openresolv`** | `systemd-resolved` / `resolvconf` | https://github.com/NetworkConfiguration/openresolv | In `nixpkgs` (`stdenv`) |
| **`scron`** | `cronie` / `systemd-timers` | https://git.2f30.org/scron/ | Not in `nixpkgs` |

## 3. Compilers, Crypto, Curses & Libraries

| Package | Replaces | Upstream URL | `nixpkgs` Status |
| :--- | :--- | :--- | :--- |
| **`lacc`** | `gcc` / `clang` | https://github.com/larmel/lacc | Not in `nixpkgs` |
| **`scc`** | `gcc` / `clang` | https://www.simple-cc.org/ | Not in `nixpkgs` |
| **`BearSSL`** | `OpenSSL` | https://bearssl.org/ | In `nixpkgs` (`stdenv`) |
| **`Monocypher`** | `libsodium` / `OpenSSL` | https://github.com/LoupVaillant/monocypher | In `nixpkgs` (`stdenv`) |
| **`LibreSSL`** | `OpenSSL` | https://github.com/libressl/portable | In `nixpkgs` (`stdenv`) |
| **`netbsd-curses`** | `ncurses` | https://github.com/sabotage-linux/netbsd-curses | In `nixpkgs` (`stdenv`) |
| **`libtommath`** | `GMP` | https://github.com/libtom/libtommath | In `nixpkgs` (`stdenv`) |

## 4. Shells, Editors, Docs & Text Tools

| Package | Replaces | Upstream URL | `nixpkgs` Status |
| :--- | :--- | :--- | :--- |
| **`oksh`** | `bash` (interactive Korn shell) | https://github.com/ibara/oksh | In `nixpkgs` (`stdenv`) |
| **`plan9port`** | GNU userland / `rc` / `sam` / `acme` | https://github.com/9fans/plan9port | In `nixpkgs` (`stdenv`) |
| **`mandoc`** | `man-db` / `groff` / `texinfo` | https://mandoc.bsd.lv/ | In `nixpkgs` (`stdenv`) |
| **`neatvi`** | `vim` / `neovim` / `emacs` | https://github.com/aligrudi/neatvi | **Not in `nixpkgs`** |
| **`nextvi`** | `vim` / `neovim` | https://github.com/kyx0r/nextvi | In `nixpkgs` (`stdenv`) |
| **`vis`** | `vim` / `neovim` | https://github.com/martanne/vis | In `nixpkgs` (`stdenv`) |
| **`abduco`** + **`dvtm`** | `GNU Screen` / heavy multiplexers | https://github.com/martanne/abduco / https://github.com/martanne/dvtm | In `nixpkgs` (`stdenv`) |
| **`json2tsv`** / **`csvquote`** / **`md4c`** | `jq` / Python text munging | https://git.codemadness.org/json2tsv/ / https://github.com/dbro/csvquote / https://github.com/mity/md4c | `md4c` in `nixpkgs` (`stdenv`) |

## 5. Graphics, Wayland/X11, Networking & Web

| Package | Replaces | Upstream URL | `nixpkgs` Status |
| :--- | :--- | :--- | :--- |
| **`velox`** | `Xorg` / heavy Wayland compositors | https://github.com/michaelforney/velox | Not in `nixpkgs` |
| **`dwm`** / **`st`** / **`dmenu`** / **`slock`** | bloated WMs / terminals / lockers | https://git.suckless.org/dwm / https://git.suckless.org/st / https://git.suckless.org/dmenu / https://git.suckless.org/slock | In `nixpkgs` (`stdenv`) |
| **`quark`** | `nginx` / `apache` | https://git.suckless.org/quark | In `nixpkgs` (`stdenv`) |
| **`darkhttpd`** | `nginx` / `apache` | https://unix4lyfe.org/darkhttpd/ | In `nixpkgs` (`stdenv`) |
| **`stagit`** | `Gitea` / `GitLab` web UI | https://git.codemadness.org/stagit/ | In `nixpkgs` (`stdenv`) |
| **`ii`** / **`sic`** / **`kirc`** | heavy IRC/XMPP clients | https://git.suckless.org/ii / https://git.suckless.org/sic / https://github.com/mcpcpc/kirc | In `nixpkgs` (`stdenv`) |
| **`netsurf`** / **`dillo`** | `Chromium` / `Firefox` | https://source.netsurf-browser.org/ / https://github.com/dillo-browser/dillo | In `nixpkgs` (`stdenv`) |

## 6. Pinning

| Package | Replaces | Upstream URL | `nixpkgs` Status |
| :--- | :--- | :--- | :--- |
| **`nixtamal`** | `lon` / `npins` | https://nixtamal.toast.al/ (Darcs: https://darcs.toastal.in.th/nixtamal/stable) | Not in `nixpkgs` |
