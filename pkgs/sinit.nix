{
  mkTccPkg,
  gnumake ? null,
}:
let
  src = builtins.fetchGit {
    url = "https://git.suckless.org/sinit";
    rev = "28c44b6b94a870f2942c37f9cfbae8b770595712";
  };
in
mkTccPkg {
  pname = "sinit";
  version = "0.9-git";
  inherit src;
  makeCmd = if gnumake != null then "${gnumake}/bin/make" else "make";
}

