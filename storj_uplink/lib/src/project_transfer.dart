import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ffi/result_helpers.dart';
import 'ffi/types.dart' as ffi;
import 'download.dart';
import 'metadata.dart';
import 'native_helper.dart';
import 'object.dart';
import 'project.dart';
import 'upload.dart';

/// Upload and download operations on a [Project].
extension ProjectTransfer on Project {
  /// Starts an upload for the given object key in the specified bucket.
  Upload uploadObject(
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
      final result = nativeBindings.uplink_upload_object(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeOptions ?? nullptr,
      );
      final ptr = checkUploadResult(result);
      return Upload(ptr);
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      if (nativeOptions != null) calloc.free(nativeOptions);
    }
  }

  /// Starts a download of the specified object.
  Download downloadObject(
    String bucket,
    String key, {
    DownloadOptions? options,
  }) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    Pointer<ffi.UplinkDownloadOptions>? nativeOptions;

    if (options != null) {
      nativeOptions = calloc<ffi.UplinkDownloadOptions>();
      nativeOptions.ref.offset = options.offset;
      nativeOptions.ref.length = options.length;
    }

    try {
      final result = nativeBindings.uplink_download_object(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeOptions ?? nullptr,
      );
      final ptr = checkDownloadResult(result);
      return Download(ptr);
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      if (nativeOptions != null) calloc.free(nativeOptions);
    }
  }

  /// Convenience: upload bytes to an object in one call.
  StorjObject uploadBytes(
    String bucket,
    String key,
    Uint8List data, {
    DateTime? expires,
    CustomMetadata? customMetadata,
  }) {
    final upload = uploadObject(bucket, key, expires: expires);
    try {
      upload.writeAll(data);
      if (customMetadata != null) {
        upload.setCustomMetadata(customMetadata);
      }
      upload.commit();
      return upload.info;
    } catch (_) {
      try {
        upload.abort();
      } catch (_) {
        // Ignore abort errors when cleaning up.
      }
      rethrow;
    }
  }

  /// Convenience: download an entire object as bytes.
  Uint8List downloadBytes(
    String bucket,
    String key, {
    DownloadOptions? options,
  }) {
    final download = downloadObject(bucket, key, options: options);
    try {
      return download.readAll();
    } finally {
      download.close();
    }
  }
}
