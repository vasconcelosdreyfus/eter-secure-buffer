import 'dart:ffi';
import 'dart:io';

typedef SecureMallocNative = Pointer<Uint8> Function(IntPtr length);
typedef SecureMallocDart = Pointer<Uint8> Function(int length);

typedef SecureMlockNative = Int32 Function(Pointer<Uint8> ptr, IntPtr length);
typedef SecureMlockDart = int Function(Pointer<Uint8> ptr, int length);

typedef SecureMemsetNative = Void Function(Pointer<Uint8> ptr, IntPtr length);
typedef SecureMemsetDart = void Function(Pointer<Uint8> ptr, int length);

typedef SecureMunlockNative = Int32 Function(Pointer<Uint8> ptr, IntPtr length);
typedef SecureMunlockDart = int Function(Pointer<Uint8> ptr, int length);

typedef SecureFreeNative = Void Function(Pointer<Uint8> ptr);
typedef SecureFreeDart = void Function(Pointer<Uint8> ptr);

typedef SecureCopyNative = Void Function(
    Pointer<Uint8> dst, Pointer<Uint8> src, IntPtr length);
typedef SecureCopyDart = void Function(
    Pointer<Uint8> dst, Pointer<Uint8> src, int length);

class SecureBufferBindings {
  static SecureBufferBindings? _instance;

  final SecureMallocDart secureMalloc;
  final SecureMlockDart secureMlock;
  final SecureMemsetDart secureMemset;
  final SecureMunlockDart secureMunlock;
  final SecureFreeDart secureFree;
  final SecureCopyDart secureCopy;

  SecureBufferBindings._({
    required this.secureMalloc,
    required this.secureMlock,
    required this.secureMemset,
    required this.secureMunlock,
    required this.secureFree,
    required this.secureCopy,
  });

  factory SecureBufferBindings() {
    if (_instance != null) return _instance!;

    final DynamicLibrary nativeLib;
    if (Platform.isAndroid) {
      nativeLib = DynamicLibrary.open('libsecure_buffer.so');
    } else if (Platform.isIOS) {
      nativeLib = DynamicLibrary.process();
    } else if (Platform.isMacOS) {
      nativeLib = DynamicLibrary.open('libsecure_buffer.dylib');
    } else if (Platform.isLinux) {
      nativeLib = DynamicLibrary.open('libsecure_buffer.so');
    } else {
      throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
    }

    _instance = SecureBufferBindings._(
      secureMalloc: nativeLib
          .lookupFunction<SecureMallocNative, SecureMallocDart>('secure_malloc'),
      secureMlock: nativeLib
          .lookupFunction<SecureMlockNative, SecureMlockDart>('secure_mlock'),
      secureMemset: nativeLib
          .lookupFunction<SecureMemsetNative, SecureMemsetDart>('secure_memset'),
      secureMunlock: nativeLib
          .lookupFunction<SecureMunlockNative, SecureMunlockDart>('secure_munlock'),
      secureFree: nativeLib
          .lookupFunction<SecureFreeNative, SecureFreeDart>('secure_free'),
      secureCopy: nativeLib
          .lookupFunction<SecureCopyNative, SecureCopyDart>('secure_copy'),
    );

    return _instance!;
  }
}
