// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'types.dart';
import 'bindings_base.dart';

// ---------------------------------------------------------------------------
// Native function typedefs (C signatures)
// ---------------------------------------------------------------------------

// Bucket
typedef _uplink_stat_bucket_C = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef _uplink_create_bucket_C = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef _uplink_ensure_bucket_C = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef _uplink_delete_bucket_C = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef _uplink_delete_bucket_with_objects_C = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef _uplink_free_bucket_result_C = Void Function(UplinkBucketResult);
typedef _uplink_free_bucket_C = Void Function(Pointer<UplinkBucket>);

// Bucket iterator
typedef _uplink_list_buckets_C = Pointer<UplinkBucketIterator> Function(
  Pointer<UplinkProject>,
  Pointer<UplinkListBucketsOptions>,
);
typedef _uplink_bucket_iterator_next_C = Bool Function(
  Pointer<UplinkBucketIterator>,
);
typedef _uplink_bucket_iterator_err_C = Pointer<UplinkError> Function(
  Pointer<UplinkBucketIterator>,
);
typedef _uplink_bucket_iterator_item_C = Pointer<UplinkBucket> Function(
  Pointer<UplinkBucketIterator>,
);
typedef _uplink_free_bucket_iterator_C = Void Function(
  Pointer<UplinkBucketIterator>,
);

// Object
typedef _uplink_stat_object_C = UplinkObjectResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef _uplink_delete_object_C = UplinkObjectResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef _uplink_update_object_metadata_C = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  UplinkCustomMetadata,
  Pointer<UplinkUploadObjectMetadataOptions>,
);
typedef _uplink_free_object_result_C = Void Function(UplinkObjectResult);
typedef _uplink_free_object_C = Void Function(Pointer<UplinkObject>);

// Object iterator
typedef _uplink_list_objects_C = Pointer<UplinkObjectIterator> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<UplinkListObjectsOptions>,
);
typedef _uplink_object_iterator_next_C = Bool Function(
  Pointer<UplinkObjectIterator>,
);
typedef _uplink_object_iterator_err_C = Pointer<UplinkError> Function(
  Pointer<UplinkObjectIterator>,
);
typedef _uplink_object_iterator_item_C = Pointer<UplinkObject> Function(
  Pointer<UplinkObjectIterator>,
);
typedef _uplink_free_object_iterator_C = Void Function(
  Pointer<UplinkObjectIterator>,
);

// Upload
typedef _uplink_upload_object_C = UplinkUploadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkUploadOptions>,
);
typedef _uplink_upload_write_C = UplinkWriteResult Function(
  Pointer<UplinkUpload>,
  Pointer<Uint8>,
  IntPtr,
);
typedef _uplink_upload_commit_C = Pointer<UplinkError> Function(
  Pointer<UplinkUpload>,
);
typedef _uplink_upload_abort_C = Pointer<UplinkError> Function(
  Pointer<UplinkUpload>,
);
typedef _uplink_upload_info_C = UplinkObjectResult Function(
  Pointer<UplinkUpload>,
);
typedef _uplink_upload_set_custom_metadata_C = Pointer<UplinkError> Function(
  Pointer<UplinkUpload>,
  UplinkCustomMetadata,
);
typedef _uplink_free_write_result_C = Void Function(UplinkWriteResult);
typedef _uplink_free_upload_result_C = Void Function(UplinkUploadResult);

// Download
typedef _uplink_download_object_C = UplinkDownloadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkDownloadOptions>,
);
typedef _uplink_download_read_C = UplinkReadResult Function(
  Pointer<UplinkDownload>,
  Pointer<Uint8>,
  IntPtr,
);
typedef _uplink_download_info_C = UplinkObjectResult Function(
  Pointer<UplinkDownload>,
);
typedef _uplink_free_read_result_C = Void Function(UplinkReadResult);
typedef _uplink_close_download_C = Pointer<UplinkError> Function(
  Pointer<UplinkDownload>,
);
typedef _uplink_free_download_result_C = Void Function(UplinkDownloadResult);

// ---------------------------------------------------------------------------
// Dart function typedefs (Dart signatures)
// ---------------------------------------------------------------------------

// Bucket
typedef UplinkStatBucket = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef UplinkCreateBucket = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef UplinkEnsureBucket = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef UplinkDeleteBucket = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef UplinkDeleteBucketWithObjects = UplinkBucketResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
);
typedef UplinkFreeBucketResult = void Function(UplinkBucketResult);
typedef UplinkFreeBucket = void Function(Pointer<UplinkBucket>);

// Bucket iterator
typedef UplinkListBuckets = Pointer<UplinkBucketIterator> Function(
  Pointer<UplinkProject>,
  Pointer<UplinkListBucketsOptions>,
);
typedef UplinkBucketIteratorNext = bool Function(
  Pointer<UplinkBucketIterator>,
);
typedef UplinkBucketIteratorErr = Pointer<UplinkError> Function(
  Pointer<UplinkBucketIterator>,
);
typedef UplinkBucketIteratorItem = Pointer<UplinkBucket> Function(
  Pointer<UplinkBucketIterator>,
);
typedef UplinkFreeBucketIterator = void Function(
  Pointer<UplinkBucketIterator>,
);

// Object
typedef UplinkStatObject = UplinkObjectResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef UplinkDeleteObject = UplinkObjectResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef UplinkUpdateObjectMetadata = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  UplinkCustomMetadata,
  Pointer<UplinkUploadObjectMetadataOptions>,
);
typedef UplinkFreeObjectResult = void Function(UplinkObjectResult);
typedef UplinkFreeObject = void Function(Pointer<UplinkObject>);

// Object iterator
typedef UplinkListObjects = Pointer<UplinkObjectIterator> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<UplinkListObjectsOptions>,
);
typedef UplinkObjectIteratorNext = bool Function(
  Pointer<UplinkObjectIterator>,
);
typedef UplinkObjectIteratorErr = Pointer<UplinkError> Function(
  Pointer<UplinkObjectIterator>,
);
typedef UplinkObjectIteratorItem = Pointer<UplinkObject> Function(
  Pointer<UplinkObjectIterator>,
);
typedef UplinkFreeObjectIterator = void Function(
  Pointer<UplinkObjectIterator>,
);

// Upload
typedef UplinkUploadObject = UplinkUploadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkUploadOptions>,
);
typedef UplinkUploadWrite = UplinkWriteResult Function(
  Pointer<UplinkUpload>,
  Pointer<Uint8>,
  int,
);
typedef UplinkUploadCommit = Pointer<UplinkError> Function(
  Pointer<UplinkUpload>,
);
typedef UplinkUploadAbort = Pointer<UplinkError> Function(
  Pointer<UplinkUpload>,
);
typedef UplinkUploadInfoFn = UplinkObjectResult Function(
  Pointer<UplinkUpload>,
);
typedef UplinkUploadSetCustomMetadata = Pointer<UplinkError> Function(
  Pointer<UplinkUpload>,
  UplinkCustomMetadata,
);
typedef UplinkFreeWriteResult = void Function(UplinkWriteResult);
typedef UplinkFreeUploadResult = void Function(UplinkUploadResult);

// Download
typedef UplinkDownloadObject = UplinkDownloadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkDownloadOptions>,
);
typedef UplinkDownloadRead = UplinkReadResult Function(
  Pointer<UplinkDownload>,
  Pointer<Uint8>,
  int,
);
typedef UplinkDownloadInfoFn = UplinkObjectResult Function(
  Pointer<UplinkDownload>,
);
typedef UplinkFreeReadResult = void Function(UplinkReadResult);
typedef UplinkCloseDownload = Pointer<UplinkError> Function(
  Pointer<UplinkDownload>,
);
typedef UplinkFreeDownloadResult = void Function(UplinkDownloadResult);

// ---------------------------------------------------------------------------
// Storage bindings mixin
// ---------------------------------------------------------------------------

mixin StorageBindings on UplinkBindingsBase {
  // Bucket
  late final uplink_stat_bucket =
      lib.lookupFunction<_uplink_stat_bucket_C, UplinkStatBucket>(
        'uplink_stat_bucket',
      );

  late final uplink_create_bucket =
      lib.lookupFunction<_uplink_create_bucket_C, UplinkCreateBucket>(
        'uplink_create_bucket',
      );

  late final uplink_ensure_bucket =
      lib.lookupFunction<_uplink_ensure_bucket_C, UplinkEnsureBucket>(
        'uplink_ensure_bucket',
      );

  late final uplink_delete_bucket =
      lib.lookupFunction<_uplink_delete_bucket_C, UplinkDeleteBucket>(
        'uplink_delete_bucket',
      );

  late final uplink_delete_bucket_with_objects = lib.lookupFunction<
    _uplink_delete_bucket_with_objects_C,
    UplinkDeleteBucketWithObjects
  >('uplink_delete_bucket_with_objects');

  late final uplink_free_bucket_result = lib
      .lookupFunction<_uplink_free_bucket_result_C, UplinkFreeBucketResult>(
        'uplink_free_bucket_result',
      );

  late final uplink_free_bucket =
      lib.lookupFunction<_uplink_free_bucket_C, UplinkFreeBucket>(
        'uplink_free_bucket',
      );

  // Bucket iterator
  late final uplink_list_buckets =
      lib.lookupFunction<_uplink_list_buckets_C, UplinkListBuckets>(
        'uplink_list_buckets',
      );

  late final uplink_bucket_iterator_next = lib.lookupFunction<
    _uplink_bucket_iterator_next_C,
    UplinkBucketIteratorNext
  >('uplink_bucket_iterator_next');

  late final uplink_bucket_iterator_err = lib
      .lookupFunction<_uplink_bucket_iterator_err_C, UplinkBucketIteratorErr>(
        'uplink_bucket_iterator_err',
      );

  late final uplink_bucket_iterator_item = lib.lookupFunction<
    _uplink_bucket_iterator_item_C,
    UplinkBucketIteratorItem
  >('uplink_bucket_iterator_item');

  late final uplink_free_bucket_iterator = lib.lookupFunction<
    _uplink_free_bucket_iterator_C,
    UplinkFreeBucketIterator
  >('uplink_free_bucket_iterator');

  // Object
  late final uplink_stat_object =
      lib.lookupFunction<_uplink_stat_object_C, UplinkStatObject>(
        'uplink_stat_object',
      );

  late final uplink_delete_object =
      lib.lookupFunction<_uplink_delete_object_C, UplinkDeleteObject>(
        'uplink_delete_object',
      );

  late final uplink_update_object_metadata = lib.lookupFunction<
    _uplink_update_object_metadata_C,
    UplinkUpdateObjectMetadata
  >('uplink_update_object_metadata');

  late final uplink_free_object_result = lib
      .lookupFunction<_uplink_free_object_result_C, UplinkFreeObjectResult>(
        'uplink_free_object_result',
      );

  late final uplink_free_object =
      lib.lookupFunction<_uplink_free_object_C, UplinkFreeObject>(
        'uplink_free_object',
      );

  // Object iterator
  late final uplink_list_objects =
      lib.lookupFunction<_uplink_list_objects_C, UplinkListObjects>(
        'uplink_list_objects',
      );

  late final uplink_object_iterator_next = lib.lookupFunction<
    _uplink_object_iterator_next_C,
    UplinkObjectIteratorNext
  >('uplink_object_iterator_next');

  late final uplink_object_iterator_err = lib
      .lookupFunction<_uplink_object_iterator_err_C, UplinkObjectIteratorErr>(
        'uplink_object_iterator_err',
      );

  late final uplink_object_iterator_item = lib.lookupFunction<
    _uplink_object_iterator_item_C,
    UplinkObjectIteratorItem
  >('uplink_object_iterator_item');

  late final uplink_free_object_iterator = lib.lookupFunction<
    _uplink_free_object_iterator_C,
    UplinkFreeObjectIterator
  >('uplink_free_object_iterator');

  // Upload
  late final uplink_upload_object =
      lib.lookupFunction<_uplink_upload_object_C, UplinkUploadObject>(
        'uplink_upload_object',
      );

  late final uplink_upload_write =
      lib.lookupFunction<_uplink_upload_write_C, UplinkUploadWrite>(
        'uplink_upload_write',
      );

  late final uplink_upload_commit =
      lib.lookupFunction<_uplink_upload_commit_C, UplinkUploadCommit>(
        'uplink_upload_commit',
      );

  late final uplink_upload_abort =
      lib.lookupFunction<_uplink_upload_abort_C, UplinkUploadAbort>(
        'uplink_upload_abort',
      );

  late final uplink_upload_info =
      lib.lookupFunction<_uplink_upload_info_C, UplinkUploadInfoFn>(
        'uplink_upload_info',
      );

  late final uplink_upload_set_custom_metadata = lib.lookupFunction<
    _uplink_upload_set_custom_metadata_C,
    UplinkUploadSetCustomMetadata
  >('uplink_upload_set_custom_metadata');

  late final uplink_free_write_result =
      lib.lookupFunction<_uplink_free_write_result_C, UplinkFreeWriteResult>(
        'uplink_free_write_result',
      );

  late final uplink_free_upload_result = lib
      .lookupFunction<_uplink_free_upload_result_C, UplinkFreeUploadResult>(
        'uplink_free_upload_result',
      );

  // Download
  late final uplink_download_object =
      lib.lookupFunction<_uplink_download_object_C, UplinkDownloadObject>(
        'uplink_download_object',
      );

  late final uplink_download_read =
      lib.lookupFunction<_uplink_download_read_C, UplinkDownloadRead>(
        'uplink_download_read',
      );

  late final uplink_download_info =
      lib.lookupFunction<_uplink_download_info_C, UplinkDownloadInfoFn>(
        'uplink_download_info',
      );

  late final uplink_free_read_result =
      lib.lookupFunction<_uplink_free_read_result_C, UplinkFreeReadResult>(
        'uplink_free_read_result',
      );

  late final uplink_close_download =
      lib.lookupFunction<_uplink_close_download_C, UplinkCloseDownload>(
        'uplink_close_download',
      );

  late final uplink_free_download_result = lib.lookupFunction<
    _uplink_free_download_result_C,
    UplinkFreeDownloadResult
  >('uplink_free_download_result');
}
