#include <dirent.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int copy_file(const char *src, const char *dst, mode_t mode) {
  int in = open(src, O_RDONLY);
  if (in < 0) return -1;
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

static int copy_dir(const char *src, const char *dst) {
  struct stat st;
  if (stat(src, &st) != 0) return -1;
  if (mkdir(dst, 0755) != 0 && stat(dst, &st) != 0) return -1;
  DIR *d = opendir(src);
  if (!d) return -1;
  struct dirent *ent;
  while ((ent = readdir(d)) != NULL) {
    if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0) continue;
    size_t sl = strlen(src), dl = strlen(dst), nl = strlen(ent->d_name);
    char *sp = malloc(sl + nl + 2);
    char *dp = malloc(dl + nl + 2);
    if (!sp || !dp) { free(sp); free(dp); closedir(d); return -1; }
    memcpy(sp, src, sl); sp[sl] = '/'; memcpy(sp + sl + 1, ent->d_name, nl + 1);
    memcpy(dp, dst, dl); dp[dl] = '/'; memcpy(dp + dl + 1, ent->d_name, nl + 1);
    struct stat est;
    int rc = 0;
    if (lstat(sp, &est) == 0) {
      if (S_ISDIR(est.st_mode)) rc = copy_dir(sp, dp);
      else if (S_ISREG(est.st_mode)) rc = copy_file(sp, dp, est.st_mode & 0777);
    }
    free(sp); free(dp);
    if (rc != 0) { closedir(d); return -1; }
  }
  closedir(d);
  return 0;
}

int main(int argc, char **argv) {
  if (argc != 3) return 2;
  return copy_dir(argv[1], argv[2]) == 0 ? 0 : 1;
}
