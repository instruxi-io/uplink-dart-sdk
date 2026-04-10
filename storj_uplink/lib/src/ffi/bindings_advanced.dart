// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'types.dart';
import 'bindings_base.dart';

// ---------------------------------------------------------------------------
// Native function typedefs (C signatures)
// ---------------------------------------------------------------------------

// Encryption
typedef _uplink_derive_encryption_key_C = UplinkEncryptionKeyResult Function(
  Pointer<Utf8>,
  Pointer<Uint8>,
  IntPtr,
);
typedef _uplink_free_encryption_key_result_C = Void Function(
  UplinkEncryptionKeyResult,
);

// Copy / Move
typedef _uplink_copy_object_C = UplinkObjectResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkCopyObjectOptions>,
);
typedef _uplink_move_object_C = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkMoveObjectOptions>,
);

// Multipart
typedef _uplink_begin_upload_C = UplinkUploadInfoResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkUploadOptions>,
);
typedef _uplink_commit_upload_C = UplinkCommitUploadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkCommitUploadOptions>,
);
typedef _uplink_abort_upload_C = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef _uplink_upload_part_C = UplinkPartUploadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Uint32,
);
typedef _uplink_part_upload_write_C = UplinkWriteResult Function(
  Pointer<UplinkPartUpload>,
  Pointer<Uint8>,
  IntPtr,
);
typedef _uplink_part_upload_commit_C = Pointer<UplinkError> Function(
  Pointer<UplinkPartUpload>,
);
typedef _uplink_part_upload_abort_C = Pointer<UplinkError> Function(
  Pointer<UplinkPartUpload>,
);
typedef _uplink_part_upload_set_etag_C = Pointer<UplinkError> Function(
  Pointer<UplinkPartUpload>,
  Pointer<Utf8>,
);
typedef _uplink_part_upload_info_C = UplinkPartResult Function(
  Pointer<UplinkPartUpload>,
);
typedef _uplink_free_upload_info_result_C = Void Function(
  UplinkUploadInfoResult,
);
typedef _uplink_free_upload_info_C = Void Function(Pointer<UplinkUploadInfo>);
typedef _uplink_free_commit_upload_result_C = Void Function(
  UplinkCommitUploadResult,
);
typedef _uplink_free_part_result_C = Void Function(UplinkPartResult);
typedef _uplink_free_part_upload_result_C = Void Function(
  UplinkPartUploadResult,
);
typedef _uplink_free_part_C = Void Function(Pointer<UplinkPart>);

// Upload iterator
typedef _uplink_list_uploads_C = Pointer<UplinkUploadIterator> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<UplinkListUploadsOptions>,
);
typedef _uplink_upload_iterator_next_C = Bool Function(
  Pointer<UplinkUploadIterator>,
);
typedef _uplink_upload_iterator_err_C = Pointer<UplinkError> Function(
  Pointer<UplinkUploadIterator>,
);
typedef _uplink_upload_iterator_item_C = Pointer<UplinkUploadInfo> Function(
  Pointer<UplinkUploadIterator>,
);
typedef _uplink_free_upload_iterator_C = Void Function(
  Pointer<UplinkUploadIterator>,
);

// Part iterator
typedef _uplink_list_upload_parts_C = Pointer<UplinkPartIterator> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkListUploadPartsOptions>,
);
typedef _uplink_part_iterator_next_C = Bool Function(
  Pointer<UplinkPartIterator>,
);
typedef _uplink_part_iterator_err_C = Pointer<UplinkError> Function(
  Pointer<UplinkPartIterator>,
);
typedef _uplink_part_iterator_item_C = Pointer<UplinkPart> Function(
  Pointer<UplinkPartIterator>,
);
typedef _uplink_free_part_iterator_C = Void Function(
  Pointer<UplinkPartIterator>,
);

// ---------------------------------------------------------------------------
// Dart function typedefs (Dart signatures)
// ---------------------------------------------------------------------------

// Encryption
typedef UplinkDeriveEncryptionKey = UplinkEncryptionKeyResult Function(
  Pointer<Utf8>,
  Pointer<Uint8>,
  int,
);
typedef UplinkFreeEncryptionKeyResult = void Function(
  UplinkEncryptionKeyResult,
);

// Copy / Move
typedef UplinkCopyObject = UplinkObjectResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkCopyObjectOptions>,
);
typedef UplinkMoveObject = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkMoveObjectOptions>,
);

// Multipart
typedef UplinkBeginUpload = UplinkUploadInfoResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkUploadOptions>,
);
typedef UplinkCommitUpload = UplinkCommitUploadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkCommitUploadOptions>,
);
typedef UplinkAbortUpload = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef UplinkUploadPart = UplinkPartUploadResult Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  int,
);
typedef UplinkPartUploadWrite = UplinkWriteResult Function(
  Pointer<UplinkPartUpload>,
  Pointer<Uint8>,
  int,
);
typedef UplinkPartUploadCommit = Pointer<UplinkError> Function(
  Pointer<UplinkPartUpload>,
);
typedef UplinkPartUploadAbort = Pointer<UplinkError> Function(
  Pointer<UplinkPartUpload>,
);
typedef UplinkPartUploadSetEtag = Pointer<UplinkError> Function(
  Pointer<UplinkPartUpload>,
  Pointer<Utf8>,
);
typedef UplinkPartUploadInfoFn = UplinkPartResult Function(
  Pointer<UplinkPartUpload>,
);
typedef UplinkFreeUploadInfoResult = void Function(UplinkUploadInfoResult);
typedef UplinkFreeUploadInfo = void Function(Pointer<UplinkUploadInfo>);
typedef UplinkFreeCommitUploadResult = void Function(
  UplinkCommitUploadResult,
);
typedef UplinkFreePartResult = void Function(UplinkPartResult);
typedef UplinkFreePartUploadResult = void Function(UplinkPartUploadResult);
typedef UplinkFreePart = void Function(Pointer<UplinkPart>);

// Upload iterator
typedef UplinkListUploads = Pointer<UplinkUploadIterator> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<UplinkListUploadsOptions>,
);
typedef UplinkUploadIteratorNext = bool Function(
  Pointer<UplinkUploadIterator>,
);
typedef UplinkUploadIteratorErr = Pointer<UplinkError> Function(
  Pointer<UplinkUploadIterator>,
);
typedef UplinkUploadIteratorItem = Pointer<UplinkUploadInfo> Function(
  Pointer<UplinkUploadIterator>,
);
typedef UplinkFreeUploadIterator = void Function(
  Pointer<UplinkUploadIterator>,
);

// Part iterator
typedef UplinkListUploadParts = Pointer<UplinkPartIterator> Function(
  Pointer<UplinkProject>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkListUploadPartsOptions>,
);
typedef UplinkPartIteratorNext = bool Function(Pointer<UplinkPartIterator>);
typedef UplinkPartIteratorErr = Pointer<UplinkError> Function(
  Pointer<UplinkPartIterator>,
);
typedef UplinkPartIteratorItem = Pointer<UplinkPart> Function(
  Pointer<UplinkPartIterator>,
);
typedef UplinkFreePartIterator = void Function(Pointer<UplinkPartIterator>);

// ---------------------------------------------------------------------------
// Advanced bindings mixin
// ---------------------------------------------------------------------------

mixin AdvancedBindings on UplinkBindingsBase {
  // Encryption
  late final uplink_derive_encryption_key = lib.lookupFunction<
    _uplink_derive_encryption_key_C,
    UplinkDeriveEncryptionKey
  >('uplink_derive_encryption_key');

  late final uplink_free_encryption_key_result = lib.lookupFunction<
    _uplink_free_encryption_key_result_C,
    UplinkFreeEncryptionKeyResult
  >('uplink_free_encryption_key_result');

  // Copy / Move
  late final uplink_copy_object =
      lib.lookupFunction<_uplink_copy_object_C, UplinkCopyObject>(
        'uplink_copy_object',
      );

  late final uplink_move_object =
      lib.lookupFunction<_uplink_move_object_C, UplinkMoveObject>(
        'uplink_move_object',
      );

  // Multipart
  late final uplink_begin_upload =
      lib.lookupFunction<_uplink_begin_upload_C, UplinkBeginUpload>(
        'uplink_begin_upload',
      );

  late final uplink_commit_upload =
      lib.lookupFunction<_uplink_commit_upload_C, UplinkCommitUpload>(
        'uplink_commit_upload',
      );

  late final uplink_abort_upload =
      lib.lookupFunction<_uplink_abort_upload_C, UplinkAbortUpload>(
        'uplink_abort_upload',
      );

  late final uplink_upload_part =
      lib.lookupFunction<_uplink_upload_part_C, UplinkUploadPart>(
        'uplink_upload_part',
      );

  late final uplink_part_upload_write =
      lib.lookupFunction<_uplink_part_upload_write_C, UplinkPartUploadWrite>(
        'uplink_part_upload_write',
      );

  late final uplink_part_upload_commit = lib
      .lookupFunction<_uplink_part_upload_commit_C, UplinkPartUploadCommit>(
        'uplink_part_upload_commit',
      );

  late final uplink_part_upload_abort =
      lib.lookupFunction<_uplink_part_upload_abort_C, UplinkPartUploadAbort>(
        'uplink_part_upload_abort',
      );

  late final uplink_part_upload_set_etag = lib.lookupFunction<
    _uplink_part_upload_set_etag_C,
    UplinkPartUploadSetEtag
  >('uplink_part_upload_set_etag');

  late final uplink_part_upload_info =
      lib.lookupFunction<_uplink_part_upload_info_C, UplinkPartUploadInfoFn>(
        'uplink_part_upload_info',
      );

  late final uplink_free_upload_info_result = lib.lookupFunction<
    _uplink_free_upload_info_result_C,
    UplinkFreeUploadInfoResult
  >('uplink_free_upload_info_result');

  late final uplink_free_upload_info =
      lib.lookupFunction<_uplink_free_upload_info_C, UplinkFreeUploadInfo>(
        'uplink_free_upload_info',
      );

  late final uplink_free_commit_upload_result = lib.lookupFunction<
    _uplink_free_commit_upload_result_C,
    UplinkFreeCommitUploadResult
  >('uplink_free_commit_upload_result');

  late final uplink_free_part_result =
      lib.lookupFunction<_uplink_free_part_result_C, UplinkFreePartResult>(
        'uplink_free_part_result',
      );

  late final uplink_free_part_upload_result = lib.lookupFunction<
    _uplink_free_part_upload_result_C,
    UplinkFreePartUploadResult
  >('uplink_free_part_upload_result');

  late final uplink_free_part =
      lib.lookupFunction<_uplink_free_part_C, UplinkFreePart>(
        'uplink_free_part',
      );

  // Upload iterator
  late final uplink_list_uploads =
      lib.lookupFunction<_uplink_list_uploads_C, UplinkListUploads>(
        'uplink_list_uploads',
      );

  late final uplink_upload_iterator_next = lib.lookupFunction<
    _uplink_upload_iterator_next_C,
    UplinkUploadIteratorNext
  >('uplink_upload_iterator_next');

  late final uplink_upload_iterator_err = lib
      .lookupFunction<_uplink_upload_iterator_err_C, UplinkUploadIteratorErr>(
        'uplink_upload_iterator_err',
      );

  late final uplink_upload_iterator_item = lib.lookupFunction<
    _uplink_upload_iterator_item_C,
    UplinkUploadIteratorItem
  >('uplink_upload_iterator_item');

  late final uplink_free_upload_iterator = lib.lookupFunction<
    _uplink_free_upload_iterator_C,
    UplinkFreeUploadIterator
  >('uplink_free_upload_iterator');

  // Part iterator
  late final uplink_list_upload_parts =
      lib.lookupFunction<_uplink_list_upload_parts_C, UplinkListUploadParts>(
        'uplink_list_upload_parts',
      );

  late final uplink_part_iterator_next = lib
      .lookupFunction<_uplink_part_iterator_next_C, UplinkPartIteratorNext>(
        'uplink_part_iterator_next',
      );

  late final uplink_part_iterator_err =
      lib.lookupFunction<_uplink_part_iterator_err_C, UplinkPartIteratorErr>(
        'uplink_part_iterator_err',
      );

  late final uplink_part_iterator_item = lib
      .lookupFunction<_uplink_part_iterator_item_C, UplinkPartIteratorItem>(
        'uplink_part_iterator_item',
      );

  late final uplink_free_part_iterator = lib
      .lookupFunction<_uplink_free_part_iterator_C, UplinkFreePartIterator>(
        'uplink_free_part_iterator',
      );
}
