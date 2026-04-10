// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'types_core.dart';
import 'types_options.dart';

// ---------------------------------------------------------------------------
// Result types
// ---------------------------------------------------------------------------

final class UplinkAccessResult extends Struct {
  external Pointer<UplinkAccess> access;
  external Pointer<UplinkError> error;
}

final class UplinkProjectResult extends Struct {
  external Pointer<UplinkProject> project;
  external Pointer<UplinkError> error;
}

final class UplinkBucketResult extends Struct {
  external Pointer<UplinkBucket> bucket;
  external Pointer<UplinkError> error;
}

final class UplinkObjectResult extends Struct {
  external Pointer<UplinkObject> object;
  external Pointer<UplinkError> error;
}

final class UplinkUploadResult extends Struct {
  external Pointer<UplinkUpload> upload;
  external Pointer<UplinkError> error;
}

final class UplinkPartUploadResult extends Struct {
  external Pointer<UplinkPartUpload> part_upload;
  external Pointer<UplinkError> error;
}

final class UplinkDownloadResult extends Struct {
  external Pointer<UplinkDownload> download;
  external Pointer<UplinkError> error;
}

final class UplinkWriteResult extends Struct {
  @IntPtr()
  external int bytes_written;

  external Pointer<UplinkError> error;
}

final class UplinkReadResult extends Struct {
  @IntPtr()
  external int bytes_read;

  external Pointer<UplinkError> error;
}

final class UplinkStringResult extends Struct {
  external Pointer<Utf8> string;
  external Pointer<UplinkError> error;
}

final class UplinkEncryptionKeyResult extends Struct {
  external Pointer<UplinkEncryptionKey> encryption_key;
  external Pointer<UplinkError> error;
}

final class UplinkUploadInfoResult extends Struct {
  external Pointer<UplinkUploadInfo> info;
  external Pointer<UplinkError> error;
}

final class UplinkCommitUploadResult extends Struct {
  external Pointer<UplinkObject> object;
  external Pointer<UplinkError> error;
}

final class UplinkPartResult extends Struct {
  external Pointer<UplinkPart> part;
  external Pointer<UplinkError> error;
}

// ---------------------------------------------------------------------------
// Edge types
// ---------------------------------------------------------------------------

final class EdgeConfig extends Struct {
  external Pointer<Utf8> auth_service_address;
  external Pointer<Utf8> certificate_pem;

  @Bool()
  external bool insecure_unencrypted_connection;
}

final class EdgeRegisterAccessOptions extends Struct {
  @Bool()
  external bool is_public;
}

final class EdgeCredentials extends Struct {
  external Pointer<Utf8> access_key_id;
  external Pointer<Utf8> secret_key;
  external Pointer<Utf8> endpoint;
}

final class EdgeCredentialsResult extends Struct {
  external Pointer<EdgeCredentials> credentials;
  external Pointer<UplinkError> error;
}

final class EdgeShareURLOptions extends Struct {
  @Bool()
  external bool raw;
}
