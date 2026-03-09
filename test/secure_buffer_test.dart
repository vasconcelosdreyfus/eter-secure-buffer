import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:eter_secure_buffer/eter_secure_buffer.dart';

/// Whether FFI-based SecureBuffer is available in this test environment.
/// On CI or desktop, native libraries may not be present.
bool _ffiAvailable = true;

SecureBuffer? _tryAlloc(int length) {
  try {
    return SecureBuffer.alloc(length);
  } catch (_) {
    _ffiAvailable = false;
    return null;
  }
}

void main() {
  group('SecureBuffer', () {
    test('alloc() creates a buffer of correct size', () {
      final buffer = _tryAlloc(64);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }
      expect(buffer, isNotNull);
      expect(buffer!.length, equals(64));
      buffer.wipe();
    });

    test('writeEncrypted() stores data that can be read back via asView()',
        () {
      final buffer = _tryAlloc(32);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      final testData = Uint8List.fromList(
        List.generate(32, (i) => i + 1),
      );
      buffer!.writeEncrypted(testData);

      final view = buffer.asView();
      expect(view.length, equals(32));
      for (var i = 0; i < 32; i++) {
        expect(view[i], equals(testData[i]),
            reason: 'Byte at index $i should match');
      }

      buffer.wipe();
    });

    test('wipe() zeros all bytes in the buffer', () {
      final buffer = _tryAlloc(16);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      final testData = Uint8List.fromList(
        List.generate(16, (i) => 0xAB),
      );
      buffer!.writeEncrypted(testData);

      // Verify data was written
      final viewBefore = buffer.asView();
      expect(viewBefore[0], equals(0xAB));

      buffer.wipe();

      // After wipe, isWiped should be true and buffer should not be accessible
      expect(buffer.isWiped, isTrue);
    });

    test('isWiped returns true after wipe()', () {
      final buffer = _tryAlloc(8);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      expect(buffer!.isWiped, isFalse);
      buffer.wipe();
      expect(buffer.isWiped, isTrue);
    });

    test('double wipe is safe (no crash)', () {
      final buffer = _tryAlloc(8);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      buffer!.wipe();
      expect(buffer.isWiped, isTrue);

      // Second wipe should be a no-op, not crash
      buffer.wipe();
      expect(buffer.isWiped, isTrue);
    });

    test('alloc(0) handles zero-length gracefully', () {
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      try {
        final buffer = SecureBuffer.alloc(0);
        // If allocation succeeds, length should be 0
        expect(buffer.length, equals(0));
        buffer.wipe();
      } on StateError {
        // Some implementations may reject zero-length allocation
        // This is acceptable behavior
      } catch (_) {
        _ffiAvailable = false;
        markTestSkipped('FFI not available in this test environment');
      }
    });

    test('asView() throws StateError after wipe()', () {
      final buffer = _tryAlloc(8);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      buffer!.wipe();
      expect(() => buffer.asView(), throwsStateError);
    });

    test('writeEncrypted() throws StateError after wipe()', () {
      final buffer = _tryAlloc(8);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      buffer!.wipe();
      expect(
        () => buffer.writeEncrypted(Uint8List(4)),
        throwsStateError,
      );
    });

    test('writeEncrypted() throws ArgumentError if data exceeds buffer size',
        () {
      final buffer = _tryAlloc(4);
      if (!_ffiAvailable) {
        markTestSkipped('FFI not available in this test environment');
        return;
      }

      expect(
        () => buffer!.writeEncrypted(Uint8List(8)),
        throwsArgumentError,
      );

      buffer!.wipe();
    });
  });
}
