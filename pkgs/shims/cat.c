#include <stdio.h>

int main(int argc, char **argv) {
	char buf[8192];
	int i = 1;
	do {
		FILE *f = (i < argc && !(argv[i][0] == '-' && argv[i][1] == '\0'))
			? fopen(argv[i], "rb")
			: stdin;
		size_t n;
		if (!f) {
			perror(argv[i]);
			return 1;
		}
		while ((n = fread(buf, 1, sizeof buf, f)) > 0) {
			if (fwrite(buf, 1, n, stdout) != n) {
				perror("cat");
				if (f != stdin) fclose(f);
				return 1;
			}
		}
		if (f != stdin) fclose(f);
		i++;
	} while (i < argc);
	return 0;
}
