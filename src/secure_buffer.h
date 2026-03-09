#ifndef SECURE_BUFFER_H
#define SECURE_BUFFER_H

#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Allocate memory outside the Dart heap
uint8_t* secure_malloc(size_t length);

/// Lock memory page to prevent swap to disk
int secure_mlock(uint8_t* ptr, size_t length);

/// Overwrite memory with zeros (1-pass wipe)
void secure_memset(uint8_t* ptr, size_t length);

/// Unlock memory page
int secure_munlock(uint8_t* ptr, size_t length);

/// Free memory
void secure_free(uint8_t* ptr);

/// Copy data into secure buffer
void secure_copy(uint8_t* dst, const uint8_t* src, size_t length);

#ifdef __cplusplus
}
#endif

#endif // SECURE_BUFFER_H
