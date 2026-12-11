#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>

int main(int argc, char **argv) {
	if (argc < 3) {
		fprintf(stderr, "usage: chmod mode file...\n");
		return 1;
	}
	mode_t mode = (mode_t)strtol(argv[1], NULL, 8);
	int rc = 0;
	for (int k = 2; k < argc; k++) {
		if (chmod(argv[k], mode) != 0) {
			perror(argv[k]);
			rc = 1;
		}
	}
	return rc;
}
