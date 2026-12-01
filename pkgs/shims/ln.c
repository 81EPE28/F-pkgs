#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static const char *base_name(const char *p) {
  const char *s = strrchr(p, '/');
  return s ? s + 1 : p;
}

int main(int argc, char **argv) {
  int symbolic = 0, force = 0, i = 1;
  while (i < argc && argv[i][0] == '-' && argv[i][1] != '\0') {
    if (strcmp(argv[i], "--") == 0) { i++; break; }
    for (int j = 1; argv[i][j] != '\0'; j++) {
      if (argv[i][j] == 's') symbolic = 1;
      else if (argv[i][j] == 'f') force = 1;
    }
    i++;
  }
  int nfiles = argc - i;
  if (nfiles < 2) return 2;
  const char *dst = argv[argc - 1];
  struct stat dst_st;
  int dst_is_dir = (stat(dst, &dst_st) == 0 && S_ISDIR(dst_st.st_mode));
  if (nfiles > 2 && !dst_is_dir) return 1;
  for (int k = i; k < argc - 1; k++) {
    char buf[4096];
    const char *target = dst;
    if (dst_is_dir) {
      const char *bn = base_name(argv[k]);
      int n = snprintf(buf, sizeof(buf), "%s/%s", dst, bn);
      if (n < 0 || (size_t)n >= sizeof(buf)) return 1;
      target = buf;
    }
    if (force) unlink(target);
    int rc = symbolic ? symlink(argv[k], target) : link(argv[k], target);
    if (rc != 0) return 1;
  }
  return 0;
}
