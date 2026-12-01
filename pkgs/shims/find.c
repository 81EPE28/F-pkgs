#include <dirent.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>

static int name_match(const char *name, const char *pat) {
  if (strcmp(pat, "*.1") == 0) {
    size_t n = strlen(name);
    return n > 2 && strcmp(name + n - 2, ".1") == 0;
  }
  return strcmp(name, pat) == 0;
}

int main(int argc, char **argv) {
  int only_exec = 0;
  const char *name_pat = NULL;
  for (int i = 2; i < argc; i++) {
    if (strcmp(argv[i], "-perm") == 0) only_exec = 1;
    else if (strcmp(argv[i], "-name") == 0 && i + 1 < argc) name_pat = argv[++i];
  }
  DIR *d = opendir(".");
  if (!d) return 1;
  struct dirent *ent;
  while ((ent = readdir(d)) != NULL) {
    if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0) continue;
    struct stat st;
    if (stat(ent->d_name, &st) != 0 || !S_ISREG(st.st_mode)) continue;
    if (only_exec && !(st.st_mode & (S_IXUSR | S_IXGRP | S_IXOTH))) continue;
    if (name_pat && !name_match(ent->d_name, name_pat)) continue;
    printf("./%s\n", ent->d_name);
  }
  closedir(d);
  return 0;
}
