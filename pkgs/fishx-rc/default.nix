{
  mkTccPkg,
  src,
  version ? "0.1.0",
}:
mkTccPkg {
  pname = "fishx-rc";
  inherit version src;
  buildPhase = ''
    mkdir -p "$out/bin"
    "$CC" -std=c99 -Wall -Wextra -o "$out/bin/fishx-rc" fishx-rc.c
  '';
  installPhase = "true";
}
