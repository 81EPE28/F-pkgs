#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void emit_repl(const char *repl, const char *match, size_t mlen) {
  for (size_t i = 0; repl[i] != '\0'; i++) {
    if (repl[i] == '\\' && repl[i + 1] != '\0') {
      i++;
      if (repl[i] == 'n') putchar('\n');
      else if (repl[i] == 't') putchar('\t');
      else putchar(repl[i]);
    } else if (repl[i] == '&') {
      fwrite(match, 1, mlen, stdout);
    } else {
      putchar(repl[i]);
    }
  }
}

static void process_stream(FILE *fp, const char *pat, const char *repl, int global) {
  char *line = NULL;
  size_t cap = 0;
  ssize_t nread;
  size_t plen = strlen(pat);
  while ((nread = getline(&line, &cap, fp)) != -1) {
    size_t llen = (size_t)nread;
    int has_nl = (llen > 0 && line[llen - 1] == '\n');
    size_t body_len = has_nl ? llen - 1 : llen;
    if (strcmp(pat, ".*") == 0) {
      emit_repl(repl, line, body_len);
      if (has_nl) putchar('\n');
      continue;
    }
    char *p = line;
    while (plen > 0 && *p) {
      char *hit = strstr(p, pat);
      if (!hit) break;
      fwrite(p, 1, (size_t)(hit - p), stdout);
      emit_repl(repl, hit, plen);
      p = hit + plen;
      if (!global) break;
    }
    fputs(p, stdout);
  }
  free(line);
}

int main(int argc, char **argv) {
  const char *expr = NULL;
  int i = 1;
  while (i < argc && argv[i][0] == '-') {
    if (strcmp(argv[i], "-e") == 0 && i + 1 < argc) expr = argv[++i];
    else if (strcmp(argv[i], "--") == 0) { i++; break; }
    i++;
  }
  if (!expr && i < argc) expr = argv[i++];
  if (!expr || expr[0] != 's') return 1;
  char delim = expr[1];
  if (!delim) return 1;
  const char *p1 = strchr(expr + 2, delim);
  const char *p2 = p1 ? strchr(p1 + 1, delim) : NULL;
  if (!p1 || !p2) return 1;
  size_t pat_len = (size_t)(p1 - (expr + 2));
  char *pat = malloc(pat_len + 1);
  if (!pat) return 1;
  memcpy(pat, expr + 2, pat_len);
  pat[pat_len] = '\0';
  if (pat_len > 0 && pat[0] == '^') {
    memmove(pat, pat + 1, pat_len);
    pat_len--;
  }
  size_t rlen = (size_t)(p2 - (p1 + 1));
  char *repl = malloc(rlen + 1);
  if (!repl) return 1;
  memcpy(repl, p1 + 1, rlen);
  repl[rlen] = '\0';
  int global = strchr(p2 + 1, 'g') != NULL;
  if (i >= argc) process_stream(stdin, pat, repl, global);
  else for (; i < argc; i++) {
    FILE *fp = fopen(argv[i], "r");
    if (!fp) return 1;
    process_stream(fp, pat, repl, global);
    fclose(fp);
  }
  free(pat);
  free(repl);
  return 0;
}
