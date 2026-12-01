{ mkTccPkg }:
mkTccPkg {
  pname = "ubase";
  version = "0-unstable-2026";
  src = builtins.fetchGit {
    url = "git://git.suckless.org/ubase";
    rev = "e8249b40858651f60f9f7d6a5a68567c32a99c58";
  };
}
