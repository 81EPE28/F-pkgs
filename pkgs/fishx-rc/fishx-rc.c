#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define DEFAULT_LATCH_DIR "/run/providers-services"

static int ensure_dir(const char *dir) {
    struct stat st;
    if (stat(dir, &st) == 0) {
        return S_ISDIR(st.st_mode) ? 0 : -1;
    }
    if (mkdir(dir, 0755) == 0 || errno == EEXIST) {
        return 0;
    }
    return -1;
}

static int latch_path(char *buf, size_t cap, const char *dir, const char *unit, const char *suffix) {
    int n = snprintf(buf, cap, "%s/%s.%s", dir, unit, suffix);
    return (n > 0 && (size_t)n < cap) ? 0 : -1;
}

static int write_ready(const char *dir, const char *unit, const char *stamp) {
    char path[PATH_MAX];
    int fd;
    size_t len;

    if (latch_path(path, sizeof(path), dir, unit, "ready") != 0) {
        return -1;
    }
    fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) {
        return -1;
    }
    len = strlen(stamp);
    if (len > 0 && write(fd, stamp, len) < 0) {
        close(fd);
        return -1;
    }
    return close(fd);
}

static int resolve_self_exe(char *buf, size_t cap) {
    ssize_t n = readlink("/proc/self/exe", buf, cap - 1);
    if (n <= 0) {
        return -1;
    }
    buf[n] = '\0';
    return 0;
}

static pid_t spawn_job(const char *exe, const char *manifest_path, const char *unit) {
    pid_t pid = fork();
    if (pid < 0) {
        return -1;
    }
    if (pid == 0) {
        char *const argv[] = { (char *)exe, "job", (char *)manifest_path, (char *)unit, NULL };
        execv(exe, argv);
        _exit(127);
    }
    return pid;
}

static int reap_one(int *no_children) {
    int status;
    pid_t pid;

    *no_children = 0;
    for (;;) {
        pid = waitpid(-1, &status, 0);
        if (pid > 0) {
            return 0;
        }
        if (pid < 0 && errno == EINTR) {
            continue;
        }
        if (pid < 0 && errno == ECHILD) {
            *no_children = 1;
            return 0;
        }
        return -1;
    }
}

static void sleep_idle(void) {
    struct timespec ts;
    ts.tv_sec = 5;
    ts.tv_nsec = 0;
    while (nanosleep(&ts, &ts) == -1 && errno == EINTR) {
    }
}

static int cmd_init(const char *latch_dir, const char *manifest_path, char *const units[], size_t nunits) {
    char exe[PATH_MAX];
    size_t i;

    if (ensure_dir(latch_dir) != 0) {
        perror("fishx-rc init: latch dir");
        return 1;
    }
    if (resolve_self_exe(exe, sizeof(exe)) != 0) {
        perror("fishx-rc init: /proc/self/exe");
        return 1;
    }
    for (i = 0; i < nunits; i++) {
        if (spawn_job(exe, manifest_path, units[i]) < 0) {
            perror("fishx-rc init: spawn_job");
        }
    }
    for (;;) {
        int no_children = 0;
        if (reap_one(&no_children) != 0) {
            perror("fishx-rc init: waitpid");
            sleep_idle();
            continue;
        }
        if (no_children) {
            sleep_idle();
        }
    }
}

int main(int argc, char **argv) {
    const char *latch_dir = getenv("FISHX_LATCH_DIR");
    if (!latch_dir || latch_dir[0] == '\0') {
        latch_dir = DEFAULT_LATCH_DIR;
    }
    if (argc >= 3 && strcmp(argv[1], "init") == 0) {
        return cmd_init(latch_dir, argv[2], argv + 3, (size_t)(argc - 3));
    }
    if (argc >= 4 && strcmp(argv[1], "latch-ready") == 0) {
        return write_ready(latch_dir, argv[2], argv[3]) == 0 ? 0 : 1;
    }
    fprintf(stderr, "usage: fishx-rc init <manifest> [unit...] | latch-ready <unit> <stamp>\n");
    return 2;
}
