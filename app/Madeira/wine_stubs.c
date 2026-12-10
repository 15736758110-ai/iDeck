// wine_stubs.c - Provide missing symbols for Wine on iOS

#include <CoreFoundation/CoreFoundation.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <Availability.h>

// Wine build version string (normally generated at compile time)
const char wine_build[] = "wine-10.0-ios";

// IOPowerSources stubs - not available on iOS
CFTypeRef IOPSCopyPowerSourcesInfo(void) { return NULL; }
CFArrayRef IOPSCopyPowerSourcesList(CFTypeRef blob) { (void)blob; return NULL; }
CFDictionaryRef IOPSGetPowerSourceDescription(CFTypeRef blob, CFTypeRef ps) {
    (void)blob; (void)ps; return NULL;
}

// pipe2 - the iOS SDK up to 26.x does not ship it, but wine's ntdll/server.o
// calls it (server_pipe). Reimplement glibc semantics on top of pipe()/fcntl().
// The official build toolchain uses the iOS 27 SDK, which does have pipe2, so
// this definition is skipped there to avoid a duplicate symbol.
#if __IPHONE_OS_VERSION_MAX_ALLOWED < 270000
int pipe2(int fds[2], int flags) {
    if (pipe(fds) != 0) { return -1; }
    if ((flags & O_NONBLOCK) &&
        (fcntl(fds[0], F_SETFL, O_NONBLOCK) < 0 ||
         fcntl(fds[1], F_SETFL, O_NONBLOCK) < 0)) {
        goto fail;
    }
    if ((flags & O_CLOEXEC) &&
        (fcntl(fds[0], F_SETFD, FD_CLOEXEC) < 0 ||
         fcntl(fds[1], F_SETFD, FD_CLOEXEC) < 0)) {
        goto fail;
    }
    return 0;
fail:
    {
        int saved = errno;
        close(fds[0]);
        close(fds[1]);
        errno = saved;
        return -1;
    }
}
#endif
