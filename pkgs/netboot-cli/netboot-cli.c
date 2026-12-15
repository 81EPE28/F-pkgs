#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int has_suffix(const char *s, const char *suf) {
    size_t sl = strlen(s), fl = strlen(suf);
    return sl >= fl && strcmp(s + sl - fl, suf) == 0;
}

static void usage(const char *prog) {
    fprintf(stderr,
        "Usage: %s -i <file.iso|file.img> [-I <ip>] [-s <secrets>] [-p <pixiecore>] [--run]\n",
        prog);
}

int main(int argc, char **argv) {
    const char *image = NULL;
    const char *ip = NULL;
    const char *secrets = NULL;
    const char *pixie = getenv("NETBOOT_PIXIE_BIN");
    int run_flag = 0;

    if (!pixie || !*pixie) pixie = "pixiecore";

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-i") == 0 && i + 1 < argc) {
            image = argv[++i];
        } else if (strcmp(argv[i], "-I") == 0 && i + 1 < argc) {
            ip = argv[++i];
        } else if (strcmp(argv[i], "-s") == 0 && i + 1 < argc) {
            secrets = argv[++i];
        } else if (strcmp(argv[i], "-p") == 0 && i + 1 < argc) {
            pixie = argv[++i];
        } else if (strcmp(argv[i], "--run") == 0) {
            run_flag = 1;
        } else {
            usage(argv[0]);
            return 2;
        }
    }

    if (!image) {
        usage(argv[0]);
        return 2;
    }

    if (!has_suffix(image, ".iso") && !has_suffix(image, ".img")) {
        fprintf(stderr, "error: expected .iso or .img file: %s\n", image);
        return 1;
    }

    struct stat st;
    if (stat(image, &st) != 0 || !S_ISREG(st.st_mode)) {
        fprintf(stderr, "error: cannot stat regular image '%s': %s\n", image, strerror(errno));
        return 1;
    }

    printf("image   : %s (%lld bytes)\n", image, (long long)st.st_size);
    printf("ip      : %s\n", ip ? ip : "(dhcp/auto)");
    printf("secrets : %s\n", secrets ? secrets : "(none)");
    printf("pixiebin: %s\n", pixie);

    if (!run_flag) {
        printf("mode    : dry-run (pass --run to exec pixiecore)\n");
        return 0;
    }

    execlp(pixie, pixie, "boot", image, (char *)NULL);
    perror("execlp pixiecore failed");
    return 1;
}
