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
import 'project.dart';

/// Copy, move, and multipart upload operations on a [Project].
extension ProjectMultipart on Project {
  // -----------------------------------------------------------------------
  // Copy / Move
  // -----------------------------------------------------------------------

  /// Copies an object from one location to another.
  StorjObject copyObject(
    String sourceBucket,
    String sourceKey,
    String destBucket,
    String destKey,
  ) {
    final nativeSrcBucket = toNativeUtf8(sourceBucket);
    final nativeSrcKey = toNativeUtf8(sourceKey);
    final nativeDstBucket = toNativeUtf8(destBucket);
    final nativeDstKey = toNativeUtf8(destKey);

    try {
      final result = nativeBindings.uplink_copy_object(
        nativePtr,
        nativeSrcBucket,
        nativeSrcKey,
        nativeDstBucket,
        nativeDstKey,
        nullptr,
      );
      final ptr = checkObjectResult(result);
      final obj = objectFromNative(ptr);
      nativeBindings.uplink_free_object_result(result);
      return obj;
    } finally {
      malloc.free(nativeSrcBucket);
      malloc.free(nativeSrcKey);
      malloc.free(nativeDstBucket);
      malloc.free(nativeDstKey);
    }
  }

  /// Moves (renames) an object from one location to another.
  void moveObject(
    String sourceBucket,
    String sourceKey,
    String destBucket,
    String destKey,
  ) {
    final nativeSrcBucket = toNativeUtf8(sourceBucket);
    final nativeSrcKey = toNativeUtf8(sourceKey);
    final nativeDstBucket = toNativeUtf8(destBucket);
    final nativeDstKey = toNativeUtf8(destKey);

    try {
      final err = nativeBindings.uplink_move_object(
        nativePtr,
        nativeSrcBucket,
        nativeSrcKey,
        nativeDstBucket,
        nativeDstKey,
        nullptr,
      );
      checkError(err);
    } finally {
      malloc.free(nativeSrcBucket);
      malloc.free(nativeSrcKey);
      malloc.free(nativeDstBucket);
      malloc.free(nativeDstKey);
    }
  }

  // -----------------------------------------------------------------------
  // Multipart upload
  // -----------------------------------------------------------------------

  /// Begins a multipart upload and returns an upload ID.
  String beginUpload(
    String bucket,
    String key, {
    DateTime? expires,
  }) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    Pointer<ffi.UplinkUploadOptions>? nativeOptions;

    if (expires != null) {
      nativeOptions = calloc<ffi.UplinkUploadOptions>();
      nativeOptions.ref.expires = expires.millisecondsSinceEpoch ~/ 1000;
    }

    try {
      final result = nativeBindings.uplink_begin_upload(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeOptions ?? nullptr,
      );
      final info = checkUploadInfoResult(result);
      final uploadId = info.ref.upload_id.toDartString();
      nativeBindings.uplink_free_upload_info_result(result);
      return uploadId;
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      if (nativeOptions != null) calloc.free(nativeOptions);
    }
  }

  /// Uploads a part of a multipart upload.
  PartUpload uploadPart(
    String bucket,
    String key,
    String uploadId,
    int partNumber,
  ) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    final nativeUploadId = toNativeUtf8(uploadId);

    try {
      final result = nativeBindings.uplink_upload_part(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeUploadId,
        partNumber,
      );
      final ptr = checkPartUploadResult(result);
      return PartUpload(ptr);
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      malloc.free(nativeUploadId);
    }
  }

  /// Commits a multipart upload, assembling all parts into the final object.
  StorjObject commitUpload(
    String bucket,
    String key,
    String uploadId, {
    CustomMetadata? customMetadata,
  }) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    final nativeUploadId = toNativeUtf8(uploadId);
    Pointer<ffi.UplinkCommitUploadOptions>? nativeOptions;
    NativeMetadata? nativeMeta;

    if (customMetadata != null && customMetadata.isNotEmpty) {
      nativeOptions = calloc<ffi.UplinkCommitUploadOptions>();
      nativeMeta = NativeMetadata(customMetadata);
      nativeOptions.ref.custom_metadata = nativeMeta.ref;
    }

    try {
      final result = nativeBindings.uplink_commit_upload(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeUploadId,
        nativeOptions ?? nullptr,
      );
      final ptr = checkCommitUploadResult(result);
      final obj = objectFromNative(ptr);
      nativeBindings.uplink_free_commit_upload_result(result);
      return obj;
    } finally {
      nativeMeta?.dispose();
      if (nativeOptions != null) calloc.free(nativeOptions);
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      malloc.free(nativeUploadId);
    }
  }

  /// Aborts a multipart upload.
  void abortUpload(String bucket, String key, String uploadId) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    final nativeUploadId = toNativeUtf8(uploadId);

    try {
      final err = nativeBindings.uplink_abort_upload(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeUploadId,
      );
      checkError(err);
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      malloc.free(nativeUploadId);
    }
  }
}

// ---------------------------------------------------------------------------
// PartUpload
// ---------------------------------------------------------------------------

/// An in-progress multipart part upload.
class PartUpload {
  /// @nodoc - Internal constructor. Use [Project.uploadPart] instead.
  PartUpload(this._ptr);

  final Pointer<ffi.UplinkPartUpload> _ptr;
  bool _committed = false;
  bool _aborted = false;

  void _ensureActive() {
    if (_committed) throw StateError('PartUpload already committed');
    if (_aborted) throw StateError('PartUpload already aborted');
  }

  /// Writes data to this part.
  int write(Uint8List data) {
    _ensureActive();
    if (data.isEmpty) return 0;

    final nativeData = calloc<Uint8>(data.length);
    nativeData.asTypedList(data.length).setAll(0, data);

    try {
      final result = nativeBindings.uplink_part_upload_write(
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

  /// Sets an ETag for this part.
  void setEtag(String etag) {
    _ensureActive();
    final nativeEtag = toNativeUtf8(etag);
    try {
      final err = nativeBindings.uplink_part_upload_set_etag(_ptr, nativeEtag);
      checkError(err);
    } finally {
      malloc.free(nativeEtag);
    }
  }

  /// Commits this part upload.
  void commit() {
    _ensureActive();
    _committed = true;
    final err = nativeBindings.uplink_part_upload_commit(_ptr);
    checkError(err);
  }

  /// Aborts this part upload.
  void abort() {
    _ensureActive();
    _aborted = true;
    final err = nativeBindings.uplink_part_upload_abort(_ptr);
    checkError(err);
  }
}
