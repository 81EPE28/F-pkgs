{
  mkTccPkg,
  fetchgit,
}:
mkTccPkg {
  pname = "qbe";
  version = "1.2-unstable-2026";
  src = fetchgit {
    url = "git://c9x.me/qbe.git";
    rev = "HEAD";
    hash = "sha256-o3yvzGoGZR81kJOMN76Gh8CS4L8mSQx2VzMWqgfVhS4=";
  };
  extraMakeFlags = [ "PREFIX=$out" ];
}
