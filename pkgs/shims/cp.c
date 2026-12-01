#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int copy_one(const char *src, const char *dst) {
  struct stat st;
  if (stat(src, &st) != 0) return -1;
  int in = open(src, O_RDONLY);
  if (in < 0) return -1;
  mode_t mode = st.st_mode & 0777;
  int out = open(dst, O_WRONLY | O_CREAT | O_TRUNC, mode ? mode : 0644);
  if (out < 0) { close(in); return -1; }
  char buf[8192];
  ssize_t n;
  while ((n = read(in, buf, sizeof(buf))) > 0) {
    ssize_t off = 0;
    while (off < n) {
      ssize_t w = write(out, buf + off, (size_t)(n - off));
      if (w <= 0) { close(in); close(out); return -1; }
      off += w;
    }
  }
  close(in);
  close(out);
  return n < 0 ? -1 : 0;
}

static const char *base_name(const char *p) {
  const char *s = strrchr(p, '/');
  return s ? s + 1 : p;
}

int main(int argc, char **argv) {
  int i = 1;
  while (i < argc && argv[i][0] == '-' && argv[i][1] != '\0') {
    if (strcmp(argv[i], "--") == 0) { i++; break; }
    i++;
  }
  int nfiles = argc - i;
  if (nfiles < 2) return 2;
  const char *dst = argv[argc - 1];
  struct stat dst_st;
  int dst_is_dir = (stat(dst, &dst_st) == 0 && S_ISDIR(dst_st.st_mode));
  if (nfiles > 2 && !dst_is_dir) return 1;
  for (int k = i; k < argc - 1; k++) {
    if (dst_is_dir) {
      const char *bn = base_name(argv[k]);
      size_t dl = strlen(dst), bl = strlen(bn);
      char *target = malloc(dl + bl + 2);
      if (!target) return 1;
      memcpy(target, dst, dl);
      target[dl] = '/';
      memcpy(target + dl + 1, bn, bl + 1);
      int rc = copy_one(argv[k], target);
      free(target);
      if (rc != 0) return 1;
    } else {
      if (copy_one(argv[k], dst) != 0) return 1;
    }
  }
  return 0;
}
