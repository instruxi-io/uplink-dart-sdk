// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

// ---------------------------------------------------------------------------
// Handle types — opaque C types, only ever used behind pointers.
// ---------------------------------------------------------------------------

final class UplinkAccess extends Opaque {}
final class UplinkProject extends Opaque {}
final class UplinkDownload extends Opaque {}
final class UplinkUpload extends Opaque {}
final class UplinkEncryptionKey extends Opaque {}
final class UplinkPartUpload extends Opaque {}
final class UplinkObjectIterator extends Opaque {}
final class UplinkBucketIterator extends Opaque {}
final class UplinkUploadIterator extends Opaque {}
final class UplinkPartIterator extends Opaque {}

// ---------------------------------------------------------------------------
// Config structs
// ---------------------------------------------------------------------------

final class UplinkConfig extends Struct {
  external Pointer<Utf8> user_agent;

  @Int32()
  external int dial_timeout_milliseconds;

  external Pointer<Utf8> temp_directory;
}

// ---------------------------------------------------------------------------
// Data structs
// ---------------------------------------------------------------------------

final class UplinkBucket extends Struct {
  external Pointer<Utf8> name;

  @Int64()
  external int created;
}

final class UplinkSystemMetadata extends Struct {
  @Int64()
  external int created;

  @Int64()
  external int expires;

  @Int64()
  external int content_length;
}

final class UplinkCustomMetadataEntry extends Struct {
  external Pointer<Utf8> key;

  @IntPtr()
  external int key_length;

  external Pointer<Utf8> value;

  @IntPtr()
  external int value_length;
}

final class UplinkCustomMetadata extends Struct {
  external Pointer<UplinkCustomMetadataEntry> entries;

  @IntPtr()
  external int count;
}

final class UplinkObject extends Struct {
  external Pointer<Utf8> key;

  @Bool()
  external bool is_prefix;

  external UplinkSystemMetadata system;

  external UplinkCustomMetadata custom;
}

// ---------------------------------------------------------------------------
// Error
// ---------------------------------------------------------------------------

final class UplinkError extends Struct {
  @Int32()
  external int code;

  external Pointer<Utf8> message;
}
