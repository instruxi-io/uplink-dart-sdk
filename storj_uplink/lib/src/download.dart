import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ffi/result_helpers.dart';
import 'ffi/types.dart' as ffi;
import 'exceptions.dart';
import 'native_helper.dart';
import 'object.dart';

/// An in-progress object download.
///
/// Read data using [read] or [readAll], then call [close] to release native
/// resources. Always call [close] when done.
class Download {
  /// @nodoc - Internal constructor. Use [Project.downloadObject] instead.
  Download(this._ptr);

  final Pointer<ffi.UplinkDownload> _ptr;
  bool _closed = false;

  void _ensureOpen() {
    if (_closed) throw StateError('Download already closed');
  }

  /// Reads up to [length] bytes from the download into a [Uint8List].
  ///
  /// Returns the data read. The returned list may be shorter than [length]
  /// if fewer bytes are available. Returns an empty list at end-of-file.
  Uint8List read(int length) {
    _ensureOpen();
    final nativeBuffer = calloc<Uint8>(length);

    try {
      final result = nativeBindings.uplink_download_read(
        _ptr,
        nativeBuffer,
        length,
      );
      final bytesRead = result.bytes_read;

      if (result.error != nullptr) {
        if (result.error.ref.code == -1) {
          // EOF
          final data = Uint8List(bytesRead);
          if (bytesRead > 0) {
            data.setAll(0, nativeBuffer.asTypedList(bytesRead));
          }
          nativeBindings.uplink_free_read_result(result);
          return data;
        }
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_read_result(result);
        throw createStorjException(code, message);
      }

      final data = Uint8List(bytesRead);
      data.setAll(0, nativeBuffer.asTypedList(bytesRead));
      nativeBindings.uplink_free_read_result(result);
      return data;
    } finally {
      calloc.free(nativeBuffer);
    }
  }

  /// Reads all remaining data from the download.
  Uint8List readAll({int bufferSize = 65536}) {
    _ensureOpen();
    final chunks = <Uint8List>[];
    while (true) {
      final chunk = read(bufferSize);
      if (chunk.isEmpty) break;
      chunks.add(chunk);
    }
    if (chunks.isEmpty) return Uint8List(0);
    if (chunks.length == 1) return chunks.first;

    final totalLength = chunks.fold<int>(0, (sum, c) => sum + c.length);
    final result = Uint8List(totalLength);
    var offset = 0;
    for (final chunk in chunks) {
      result.setAll(offset, chunk);
      offset += chunk.length;
    }
    return result;
  }

  /// Returns a [Stream] of byte chunks from this download.
  ///
  /// The download is automatically closed when the stream completes or errors.
  Stream<Uint8List> asStream({int bufferSize = 65536}) async* {
    _ensureOpen();
    try {
      while (true) {
        final chunk = read(bufferSize);
        if (chunk.isEmpty) break;
        yield chunk;
      }
    } finally {
      close();
    }
  }

  /// Returns information about the downloaded object.
  StorjObject get info {
    _ensureOpen();
    final result = nativeBindings.uplink_download_info(_ptr);
    final ptr = checkObjectResult(result);
    final obj = objectFromNative(ptr);
    nativeBindings.uplink_free_object_result(result);
    return obj;
  }

  /// Closes the download and releases native resources.
  ///
  /// If the underlying close fails, the download is still marked closed
  /// to avoid double-close attempts on the native handle.
  void close() {
    if (_closed) return;
    _closed = true;
    final errPtr = nativeBindings.uplink_close_download(_ptr);
    // Always swallow close errors — the handle is consumed regardless.
    if (errPtr != nullptr) {
      nativeBindings.uplink_free_error(errPtr);
    }
  }
}

/// Options for downloading an object.
class DownloadOptions {
  const DownloadOptions({
    this.offset = 0,
    this.length = -1,
  });

  /// Byte offset to start reading from. Negative values read from the end.
  final int offset;

  /// Number of bytes to read. Negative means read to end.
  final int length;
}
