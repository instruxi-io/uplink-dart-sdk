import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi/metadata_helpers.dart';
import 'ffi/result_helpers.dart';
import 'ffi/types.dart' as ffi;
import 'exceptions.dart';
import 'metadata.dart';
import 'native_helper.dart';
import 'object.dart';
import 'project.dart';

/// Object operations on a [Project].
extension ProjectObjects on Project {
  /// Returns information about an object.
  StorjObject statObject(String bucket, String key) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    try {
      final result = nativeBindings.uplink_stat_object(
        nativePtr,
        nativeBucket,
        nativeKey,
      );
      final ptr = checkObjectResult(result);
      final obj = objectFromNative(ptr);
      nativeBindings.uplink_free_object_result(result);
      return obj;
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
    }
  }

  /// Deletes an object and returns its info.
  StorjObject deleteObject(String bucket, String key) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    try {
      final result = nativeBindings.uplink_delete_object(
        nativePtr,
        nativeBucket,
        nativeKey,
      );
      final ptr = checkObjectResult(result);
      final obj = objectFromNative(ptr);
      nativeBindings.uplink_free_object_result(result);
      return obj;
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
    }
  }

  /// Updates the custom metadata of an existing object.
  void updateObjectMetadata(
    String bucket,
    String key,
    CustomMetadata metadata,
  ) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    final nativeMeta = NativeMetadata(metadata);

    try {
      final err = nativeBindings.uplink_update_object_metadata(
        nativePtr,
        nativeBucket,
        nativeKey,
        nativeMeta.ref,
        nullptr,
      );
      checkError(err);
    } finally {
      nativeMeta.dispose();
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
    }
  }

  /// Lists objects in a bucket.
  List<StorjObject> listObjects(
    String bucket, {
    ListObjectsOptions options = const ListObjectsOptions(),
  }) {
    final nativeBucket = toNativeUtf8(bucket);
    final nativeOptions = calloc<ffi.UplinkListObjectsOptions>();
    final allocatedStrings = <Pointer<Utf8>>[];

    if (options.prefix != null) {
      final p = toNativeUtf8(options.prefix!);
      allocatedStrings.add(p);
      nativeOptions.ref.prefix = p;
    } else {
      nativeOptions.ref.prefix = nullptr;
    }
    if (options.cursor != null) {
      final c = toNativeUtf8(options.cursor!);
      allocatedStrings.add(c);
      nativeOptions.ref.cursor = c;
    } else {
      nativeOptions.ref.cursor = nullptr;
    }
    nativeOptions.ref.recursive = options.recursive;
    nativeOptions.ref.system = options.includeSystemMetadata;
    nativeOptions.ref.custom = options.includeCustomMetadata;

    try {
      final iter = nativeBindings.uplink_list_objects(
        nativePtr,
        nativeBucket,
        nativeOptions,
      );
      final objects = <StorjObject>[];

      while (nativeBindings.uplink_object_iterator_next(iter)) {
        final nativeObj = nativeBindings.uplink_object_iterator_item(iter);
        objects.add(objectFromNative(nativeObj));
        nativeBindings.uplink_free_object(nativeObj);
      }

      final errPtr = nativeBindings.uplink_object_iterator_err(iter);
      // Read error fields BEFORE freeing the iterator, which owns the error.
      int? errCode;
      String? errMessage;
      if (errPtr != nullptr) {
        errCode = errPtr.ref.code;
        errMessage = errPtr.ref.message.toDartString();
      }
      nativeBindings.uplink_free_object_iterator(iter);
      if (errCode != null) {
        throw createStorjException(errCode, errMessage!);
      }

      return objects;
    } finally {
      for (final ptr in allocatedStrings) {
        malloc.free(ptr);
      }
      calloc.free(nativeOptions);
      malloc.free(nativeBucket);
    }
  }
}
