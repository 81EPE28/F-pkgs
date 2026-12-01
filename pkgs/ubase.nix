{ mkTccPkg }:
mkTccPkg {
  pname = "ubase";
  version = "0-unstable-2026";
  src = builtins.fetchGit {
    url = "git://git.suckless.org/ubase";
    rev = "e8249b49ca3e02032dece5e0cdac3d236667a6d9";
  };
}
