import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ffi/types.dart' as ffi;
import 'exceptions.dart';
import 'native_helper.dart';

/// An encryption key derived from a passphrase and salt.
class EncryptionKey {
  EncryptionKey._(this._ptr);

  final Pointer<ffi.UplinkEncryptionKey> _ptr;
  bool _disposed = false;

  /// Derives an encryption key from a passphrase and salt.
  factory EncryptionKey.derive(String passphrase, Uint8List salt) {
    final nativePassphrase = toNativeUtf8(passphrase);
    final nativeSalt = calloc<Uint8>(salt.length);
    nativeSalt.asTypedList(salt.length).setAll(0, salt);

    try {
      final result = nativeBindings.uplink_derive_encryption_key(
        nativePassphrase,
        nativeSalt,
        salt.length,
      );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_encryption_key_result(result);
        throw createStorjException(code, message);
      }
      return EncryptionKey._(result.encryption_key);
    } finally {
      malloc.free(nativePassphrase);
      calloc.free(nativeSalt);
    }
  }

  /// The raw native pointer. Used internally.
  Pointer<ffi.UplinkEncryptionKey> get nativePtr {
    if (_disposed) throw StateError('EncryptionKey has been disposed');
    return _ptr;
  }

  /// Releases the native resources held by this encryption key.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final result = calloc<ffi.UplinkEncryptionKeyResult>();
    result.ref.encryption_key = _ptr;
    result.ref.error = nullptr;
    nativeBindings.uplink_free_encryption_key_result(result.ref);
    calloc.free(result);
  }
}
