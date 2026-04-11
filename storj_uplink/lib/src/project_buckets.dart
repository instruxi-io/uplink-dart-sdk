import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi/result_helpers.dart';
import 'ffi/types.dart' as ffi;
import 'bucket.dart';
import 'exceptions.dart';
import 'native_helper.dart';
import 'project.dart';

/// Bucket operations on a [Project].
extension ProjectBuckets on Project {
  /// Creates a new bucket. Throws [BucketAlreadyExistsException] if it exists.
  Bucket createBucket(String name) {
    final nativeName = toNativeUtf8(name);
    try {
      final result =
          nativeBindings.uplink_create_bucket(nativePtr, nativeName);
      final ptr = checkBucketResult(result);
      final bucket = bucketFromNative(ptr);
      nativeBindings.uplink_free_bucket_result(result);
      return bucket;
    } finally {
      malloc.free(nativeName);
    }
  }

  /// Creates a bucket if it does not already exist. Returns the bucket info.
  Bucket ensureBucket(String name) {
    final nativeName = toNativeUtf8(name);
    try {
      final result =
          nativeBindings.uplink_ensure_bucket(nativePtr, nativeName);
      final ptr = checkBucketResult(result);
      final bucket = bucketFromNative(ptr);
      nativeBindings.uplink_free_bucket_result(result);
      return bucket;
    } finally {
      malloc.free(nativeName);
    }
  }

  /// Returns information about a bucket.
  Bucket statBucket(String name) {
    final nativeName = toNativeUtf8(name);
    try {
      final result = nativeBindings.uplink_stat_bucket(nativePtr, nativeName);
      final ptr = checkBucketResult(result);
      final bucket = bucketFromNative(ptr);
      nativeBindings.uplink_free_bucket_result(result);
      return bucket;
    } finally {
      malloc.free(nativeName);
    }
  }

  /// Deletes an empty bucket.
  Bucket deleteBucket(String name) {
    final nativeName = toNativeUtf8(name);
    try {
      final result =
          nativeBindings.uplink_delete_bucket(nativePtr, nativeName);
      final ptr = checkBucketResult(result);
      final bucket = bucketFromNative(ptr);
      nativeBindings.uplink_free_bucket_result(result);
      return bucket;
    } finally {
      malloc.free(nativeName);
    }
  }

  /// Deletes a bucket and all its objects.
  Bucket deleteBucketWithObjects(String name) {
    final nativeName = toNativeUtf8(name);
    try {
      final result = nativeBindings.uplink_delete_bucket_with_objects(
        nativePtr,
        nativeName,
      );
      final ptr = checkBucketResult(result);
      final bucket = bucketFromNative(ptr);
      nativeBindings.uplink_free_bucket_result(result);
      return bucket;
    } finally {
      malloc.free(nativeName);
    }
  }

  /// Lists all buckets in the project.
  List<Bucket> listBuckets({String? cursor}) {
    Pointer<ffi.UplinkListBucketsOptions>? nativeOptions;
    Pointer<Utf8>? nativeCursor;

    if (cursor != null) {
      nativeOptions = calloc<ffi.UplinkListBucketsOptions>();
      nativeCursor = toNativeUtf8(cursor);
      nativeOptions.ref.cursor = nativeCursor;
    }

    try {
      final iter = nativeBindings.uplink_list_buckets(
        nativePtr,
        nativeOptions ?? nullptr,
      );
      final buckets = <Bucket>[];

      while (nativeBindings.uplink_bucket_iterator_next(iter)) {
        final nativeBucket = nativeBindings.uplink_bucket_iterator_item(iter);
        buckets.add(bucketFromNative(nativeBucket));
        nativeBindings.uplink_free_bucket(nativeBucket);
      }

      final errPtr = nativeBindings.uplink_bucket_iterator_err(iter);
      // Read error fields BEFORE freeing the iterator, which owns the error.
      int? errCode;
      String? errMessage;
      if (errPtr != nullptr) {
        errCode = errPtr.ref.code;
        errMessage = errPtr.ref.message.toDartString();
      }
      nativeBindings.uplink_free_bucket_iterator(iter);
      if (errCode != null) {
        throw createStorjException(errCode, errMessage!);
      }

      return buckets;
    } finally {
      if (nativeCursor != null) malloc.free(nativeCursor);
      if (nativeOptions != null) calloc.free(nativeOptions);
    }
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Converts a native UplinkBucket pointer to a Dart [Bucket].
Bucket bucketFromNative(Pointer<ffi.UplinkBucket> ptr) {
  return Bucket(
    name: ptr.ref.name.toDartString(),
    created: DateTime.fromMillisecondsSinceEpoch(ptr.ref.created * 1000),
  );
}
