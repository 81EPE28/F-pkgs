{
  mkTccPkg,
  fetchgit,
}:
mkTccPkg {
  pname = "ubase";
  version = "0-unstable-2026";
  src = fetchgit {
    url = "git://git.suckless.org/ubase";
    rev = "e8249b40858651f60f9f7d6a5a68567c32a99c58";
    hash = "sha256-/XwDmhIBjISUyS1hBMcfBe5i4ISKj6sJTGb4lYfJqO0=";
  };
}
