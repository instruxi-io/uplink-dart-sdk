import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../exceptions.dart';
import '../native_helper.dart';
import 'types.dart' as ffi;

/// Checks a result struct for errors, throws if non-null, frees the result,
/// and returns the extracted value.
///
/// IMPORTANT: Error code and message are read BEFORE freeing the result,
/// because freeing the result also frees the embedded error pointer.

Pointer<ffi.UplinkAccess> checkAccessResult(ffi.UplinkAccessResult result) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_access_result(result);
    throw createStorjException(code, message);
  }
  return result.access;
}

Pointer<ffi.UplinkProject> checkProjectResult(ffi.UplinkProjectResult result) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_project_result(result);
    throw createStorjException(code, message);
  }
  return result.project;
}

Pointer<ffi.UplinkBucket> checkBucketResult(ffi.UplinkBucketResult result) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_bucket_result(result);
    throw createStorjException(code, message);
  }
  return result.bucket;
}

Pointer<ffi.UplinkObject> checkObjectResult(ffi.UplinkObjectResult result) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_object_result(result);
    throw createStorjException(code, message);
  }
  return result.object;
}

String checkStringResult(ffi.UplinkStringResult result) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_string_result(result);
    throw createStorjException(code, message);
  }
  final value = result.string.toDartString();
  nativeBindings.uplink_free_string_result(result);
  return value;
}

Pointer<ffi.UplinkUpload> checkUploadResult(ffi.UplinkUploadResult result) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_upload_result(result);
    throw createStorjException(code, message);
  }
  return result.upload;
}

Pointer<ffi.UplinkDownload> checkDownloadResult(
  ffi.UplinkDownloadResult result,
) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_download_result(result);
    throw createStorjException(code, message);
  }
  return result.download;
}

Pointer<ffi.UplinkEncryptionKey> checkEncryptionKeyResult(
  ffi.UplinkEncryptionKeyResult result,
) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_encryption_key_result(result);
    throw createStorjException(code, message);
  }
  return result.encryption_key;
}

Pointer<ffi.UplinkUploadInfo> checkUploadInfoResult(
  ffi.UplinkUploadInfoResult result,
) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_upload_info_result(result);
    throw createStorjException(code, message);
  }
  return result.info;
}

Pointer<ffi.UplinkObject> checkCommitUploadResult(
  ffi.UplinkCommitUploadResult result,
) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_commit_upload_result(result);
    throw createStorjException(code, message);
  }
  return result.object;
}

Pointer<ffi.UplinkPartUpload> checkPartUploadResult(
  ffi.UplinkPartUploadResult result,
) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.uplink_free_part_upload_result(result);
    throw createStorjException(code, message);
  }
  return result.part_upload;
}

ffi.EdgeCredentialsResult checkEdgeCredentialsResultError(
  ffi.EdgeCredentialsResult result,
) {
  if (result.error != nullptr) {
    final code = result.error.ref.code;
    final message = result.error.ref.message.toDartString();
    nativeBindings.edge_free_credentials_result(result);
    throw createStorjException(code, message);
  }
  return result;
}
