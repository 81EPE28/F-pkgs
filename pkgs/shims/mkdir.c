#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

static int mkdir_one(const char *path, mode_t mode) {
	if (mkdir(path, mode) == 0)
		return 0;
	if (errno == EEXIST) {
		struct stat st;
		if (stat(path, &st) == 0 && S_ISDIR(st.st_mode))
			return 0;
	}
	perror(path);
	return -1;
}

static int mkdir_p(const char *path, mode_t mode) {
	char *buf = strdup(path);
	if (!buf) {
		perror("strdup");
		return -1;
	}
	size_t len = strlen(buf);
	while (len > 1 && buf[len - 1] == '/') {
		buf[--len] = '\0';
	}
	for (char *p = buf + 1; *p; p++) {
		if (*p == '/') {
			*p = '\0';
			if (mkdir_one(buf, mode) != 0) {
				free(buf);
				return -1;
			}
			*p = '/';
		}
	}
	if (mkdir_one(buf, mode) != 0) {
		free(buf);
		return -1;
	}
	free(buf);
	return 0;
}

int main(int argc, char **argv) {
	int parents = 0;
	int i = 1;
	while (i < argc && argv[i][0] == '-' && argv[i][1] != '\0') {
		if (strcmp(argv[i], "--") == 0) {
			i++;
			break;
		}
		for (int j = 1; argv[i][j]; j++) {
			if (argv[i][j] == 'p')
				parents = 1;
			else {
				fprintf(stderr, "mkdir: unsupported option -%c\n", argv[i][j]);
				return 1;
			}
		}
		i++;
	}
	if (i >= argc) {
		fprintf(stderr, "usage: mkdir [-p] dir...\n");
		return 1;
	}
	int rc = 0;
	for (; i < argc; i++) {
		int res = parents ? mkdir_p(argv[i], 0755) : mkdir_one(argv[i], 0755);
		if (res != 0)
			rc = 1;
	}
	return rc;
}
