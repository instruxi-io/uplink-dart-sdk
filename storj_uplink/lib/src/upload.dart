import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ffi/metadata_helpers.dart';
import 'ffi/result_helpers.dart';
import 'ffi/types.dart' as ffi;
import 'exceptions.dart';
import 'metadata.dart';
import 'native_helper.dart';
import 'object.dart';

/// An in-progress object upload.
///
/// Write data using [write] or [writeAll], then call [commit] to finalize
/// the upload. Use [abort] to cancel. Always call [commit] or [abort] to
/// release native resources.
class Upload {
  /// @nodoc - Internal constructor. Use [Project.uploadObject] instead.
  Upload(this._ptr);

  final Pointer<ffi.UplinkUpload> _ptr;
  bool _committed = false;
  bool _aborted = false;

  void _ensureActive() {
    if (_committed) throw StateError('Upload already committed');
    if (_aborted) throw StateError('Upload already aborted');
  }

  /// Writes a chunk of data to the upload. Returns the number of bytes written.
  int write(Uint8List data) {
    _ensureActive();
    if (data.isEmpty) return 0;

    final nativeData = calloc<Uint8>(data.length);
    nativeData.asTypedList(data.length).setAll(0, data);

    try {
      final result = nativeBindings.uplink_upload_write(
        _ptr,
        nativeData,
        data.length,
      );
      final bytesWritten = result.bytes_written;
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_write_result(result);
        throw createStorjException(code, message);
      }
      nativeBindings.uplink_free_write_result(result);
      return bytesWritten;
    } finally {
      calloc.free(nativeData);
    }
  }

  /// Writes all bytes from [data] to the upload, handling partial writes.
  void writeAll(Uint8List data) {
    var offset = 0;
    while (offset < data.length) {
      final chunk = Uint8List.sublistView(data, offset);
      final written = write(chunk);
      if (written == 0) {
        throw StorjException(0, 'Upload write returned 0 bytes');
      }
      offset += written;
    }
  }

  /// Sets custom metadata on the uploaded object.
  void setCustomMetadata(CustomMetadata metadata) {
    _ensureActive();
    final native = NativeMetadata(metadata);
    try {
      final err = nativeBindings.uplink_upload_set_custom_metadata(
        _ptr,
        native.ref,
      );
      checkError(err);
    } finally {
      native.dispose();
    }
  }

  /// Returns information about the upload.
  ///
  /// Can be called after [commit] to get the committed object info.
  StorjObject get info {
    if (_aborted) throw StateError('Upload already aborted');
    final result = nativeBindings.uplink_upload_info(_ptr);
    final ptr = checkObjectResult(result);
    final obj = objectFromNative(ptr);
    nativeBindings.uplink_free_object_result(result);
    return obj;
  }

  /// Commits the upload, making the object available for download.
  void commit() {
    _ensureActive();
    _committed = true;
    final err = nativeBindings.uplink_upload_commit(_ptr);
    checkError(err);
  }

  /// Aborts the upload, discarding any written data.
  void abort() {
    _ensureActive();
    _aborted = true;
    final err = nativeBindings.uplink_upload_abort(_ptr);
    checkError(err);
  }
}
