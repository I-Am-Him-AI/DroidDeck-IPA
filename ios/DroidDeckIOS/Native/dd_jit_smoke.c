#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#if defined(__APPLE__)
#include <libkern/OSCacheControl.h>
#endif

/*
 * Jailbreak / privileged IPA smoke test:
 * allocate RWX, write a tiny ARM64 function (mov w0, #42; ret), execute it.
 * Returns 0 on success, -1 on mmap failure, 1 on wrong result, 2 on unsupported arch.
 */
int dd_jit_smoke_test(void) {
#if defined(__aarch64__)
    /* mov w0, #42 ; ret */
    const unsigned char code[] = {
        0x4a, 0x05, 0x80, 0x52,
        0xc0, 0x03, 0x5f, 0xd6
    };
    const size_t page = (size_t)sysconf(_SC_PAGESIZE);
    void *mem = mmap(NULL, page, PROT_READ | PROT_WRITE | PROT_EXEC,
                     MAP_PRIVATE | MAP_ANON, -1, 0);
    if (mem == MAP_FAILED) {
        return -1;
    }

    memcpy(mem, code, sizeof(code));
#if defined(__APPLE__)
    sys_icache_invalidate(mem, sizeof(code));
#else
    __builtin___clear_cache((char *)mem, (char *)mem + sizeof(code));
#endif

    int (*fn)(void) = (int (*)(void))mem;
    int result = fn();
    munmap(mem, page);
    return result == 42 ? 0 : 1;
#else
    return 2;
#endif
}

int dd_jit_smoke_expected(void) {
    return 42;
}
