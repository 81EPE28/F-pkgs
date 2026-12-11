#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int copy_file(const char *src, const char *dst, mode_t mode) {
	int in_fd = open(src, O_RDONLY);
	if (in_fd < 0) {
		perror(src);
		return -1;
	}
	int out_fd = open(dst, O_WRONLY | O_CREAT | O_TRUNC, mode & 0777);
	if (out_fd < 0) {
		perror(dst);
		close(in_fd);
		return -1;
	}
	char buf[8192];
	ssize_t n;
	while ((n = read(in_fd, buf, sizeof buf)) > 0) {
		ssize_t off = 0;
		while (off < n) {
			ssize_t w = write(out_fd, buf + off, (size_t)(n - off));
			if (w <= 0) {
				perror(dst);
				close(in_fd);
				close(out_fd);
				return -1;
			}
			off += w;
		}
	}
	if (n < 0) {
		perror(src);
		close(in_fd);
		close(out_fd);
		return -1;
	}
	close(in_fd);
	close(out_fd);
	if (unlink(src) != 0) {
		perror(src);
		return -1;
	}
	return 0;
}

static int move_one(const char *src, const char *dst) {
	struct stat st;
	if (stat(src, &st) != 0) {
		perror(src);
		return -1;
	}
	char *target = NULL;
	struct stat dst_st;
	if (stat(dst, &dst_st) == 0 && S_ISDIR(dst_st.st_mode)) {
		const char *base = strrchr(src, '/');
		base = base ? base + 1 : src;
		size_t nlen = strlen(dst) + 1 + strlen(base) + 1;
		target = malloc(nlen);
		if (!target) {
			perror("malloc");
			return -1;
		}
		snprintf(target, nlen, "%s/%s", dst, base);
	}
	const char *final_dst = target ? target : dst;
	if (rename(src, final_dst) == 0) {
		free(target);
		return 0;
	}
	if (errno == EXDEV && S_ISREG(st.st_mode)) {
		int rc = copy_file(src, final_dst, st.st_mode);
		free(target);
		return rc;
	}
	perror(final_dst);
	free(target);
	return -1;
}

int main(int argc, char **argv) {
	int i = 1;
	while (i < argc && argv[i][0] == '-' && argv[i][1] != '\0') {
		if (strcmp(argv[i], "--") == 0) {
			i++;
			break;
		}
		i++;
	}
	if (argc - i < 2) {
		fprintf(stderr, "usage: mv [-f] src dst | mv [-f] src... dir\n");
		return 1;
	}
	const char *dst = argv[argc - 1];
	int nsrc = argc - 1 - i;
	if (nsrc > 1) {
		struct stat dst_st;
		if (stat(dst, &dst_st) != 0 || !S_ISDIR(dst_st.st_mode)) {
			fprintf(stderr, "mv: target '%s' is not a directory\n", dst);
			return 1;
		}
	}
	int rc = 0;
	for (; i < argc - 1; i++) {
		if (move_one(argv[i], dst) != 0)
			rc = 1;
	}
	return rc;
}
