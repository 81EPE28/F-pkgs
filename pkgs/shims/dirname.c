#include <libgen.h>
#include <stdio.h>

int main(int argc, char **argv) {
	if (argc != 2) {
		fprintf(stderr, "usage: dirname path\n");
		return 1;
	}
	puts(dirname(argv[1]));
	return 0;
}
