import 'dart:ffi';
import 'dart:typed_data';
import 'package:eter_secure_buffer/src/secure_buffer_ffi.dart';

/// Native memory buffer that lives outside the Dart heap.
/// Prevents plaintext from being exposed to Dart's garbage collector.
class SecureBuffer {
  final Pointer<Uint8> _ptr;
  final int length;
  bool _isWiped = false;

  SecureBuffer._(this._ptr, this.length);

  /// Allocate a secure buffer of [length] bytes.
  /// Memory is malloc'd outside Dart heap and mlock'd to prevent swap.
  factory SecureBuffer.alloc(int length) {
    final bindings = SecureBufferBindings();
    final ptr = bindings.secureMalloc(length);
    if (ptr == nullptr) {
      throw StateError('Failed to allocate secure buffer of $length bytes');
    }
    bindings.secureMlock(ptr, length);
    return SecureBuffer._(ptr, length);
  }

  /// Write encrypted data into the buffer.
  void writeEncrypted(Uint8List ciphertext) {
    _checkNotWiped();
    if (ciphertext.length > length) {
      throw ArgumentError('Ciphertext (${ciphertext.length}) exceeds buffer ($length)');
    }
    final bindings = SecureBufferBindings();
    // Allocate temporary native memory for source
    final srcPtr = bindings.secureMalloc(ciphertext.length);
    if (srcPtr == nullptr) throw StateError('Failed to allocate temp buffer');
    // Copy from Dart to native
    srcPtr.asTypedList(ciphertext.length).setAll(0, ciphertext);
    // Copy within native space
    bindings.secureCopy(_ptr, srcPtr, ciphertext.length);
    // Free temp
    bindings.secureFree(srcPtr);
  }

  /// Returns a temporary Uint8List view of the native memory.
  /// WARNING: Do not store this reference. Use it and discard immediately.
  Uint8List asView() {
    _checkNotWiped();
    return _ptr.asTypedList(length);
  }

  /// Deterministic wipe: memset(0x00) -> munlock -> free.
  /// After calling this, the buffer is invalid.
  void wipe() {
    if (_isWiped) return;
    final bindings = SecureBufferBindings();
    bindings.secureMemset(_ptr, length);
    bindings.secureMunlock(_ptr, length);
    bindings.secureFree(_ptr);
    _isWiped = true;
  }

  bool get isWiped => _isWiped;

  void _checkNotWiped() {
    if (_isWiped) {
      throw StateError('SecureBuffer has been wiped');
    }
  }
}
