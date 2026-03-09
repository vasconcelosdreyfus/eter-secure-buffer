#include "secure_buffer.h"
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>

uint8_t* secure_malloc(size_t length) {
    uint8_t* ptr = (uint8_t*)malloc(length);
    if (ptr != NULL) {
        // Zero on allocation for safety
        memset(ptr, 0, length);
    }
    return ptr;
}

int secure_mlock(uint8_t* ptr, size_t length) {
    if (ptr == NULL) return -1;
    return mlock(ptr, length);
}

void secure_memset(uint8_t* ptr, size_t length) {
    if (ptr == NULL) return;
    // Use volatile to prevent compiler optimization
    volatile uint8_t* vptr = (volatile uint8_t*)ptr;
    for (size_t i = 0; i < length; i++) {
        vptr[i] = 0x00;
    }
}

int secure_munlock(uint8_t* ptr, size_t length) {
    if (ptr == NULL) return -1;
    return munlock(ptr, length);
}

void secure_free(uint8_t* ptr) {
    if (ptr != NULL) {
        free(ptr);
    }
}

void secure_copy(uint8_t* dst, const uint8_t* src, size_t length) {
    if (dst != NULL && src != NULL) {
        memcpy(dst, src, length);
    }
}
