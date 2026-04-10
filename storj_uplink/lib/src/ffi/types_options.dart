// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'types_core.dart';

// ---------------------------------------------------------------------------
// Options structs
// ---------------------------------------------------------------------------

final class UplinkUploadOptions extends Struct {
  @Int64()
  external int expires;
}

final class UplinkDownloadOptions extends Struct {
  @Int64()
  external int offset;

  @Int64()
  external int length;
}

final class UplinkListObjectsOptions extends Struct {
  external Pointer<Utf8> prefix;
  external Pointer<Utf8> cursor;

  @Bool()
  external bool recursive;

  @Bool()
  external bool system;

  @Bool()
  external bool custom;
}

final class UplinkListUploadsOptions extends Struct {
  external Pointer<Utf8> prefix;
  external Pointer<Utf8> cursor;

  @Bool()
  external bool recursive;

  @Bool()
  external bool system;

  @Bool()
  external bool custom;
}

final class UplinkListBucketsOptions extends Struct {
  external Pointer<Utf8> cursor;
}

final class UplinkListUploadPartsOptions extends Struct {
  @Uint32()
  external int cursor;
}

// ---------------------------------------------------------------------------
// Permission / sharing
// ---------------------------------------------------------------------------

final class UplinkPermission extends Struct {
  @Bool()
  external bool allow_download;

  @Bool()
  external bool allow_upload;

  @Bool()
  external bool allow_list;

  @Bool()
  external bool allow_delete;

  @Int64()
  external int not_before;

  @Int64()
  external int not_after;
}

final class UplinkSharePrefix extends Struct {
  external Pointer<Utf8> bucket;
  external Pointer<Utf8> prefix;
}

// ---------------------------------------------------------------------------
// Part
// ---------------------------------------------------------------------------

final class UplinkPart extends Struct {
  @Uint32()
  external int part_number;

  @IntPtr()
  external int size;

  @Int64()
  external int modified;

  external Pointer<Utf8> etag;

  @IntPtr()
  external int etag_length;
}

// ---------------------------------------------------------------------------
// Upload info
// ---------------------------------------------------------------------------

final class UplinkUploadInfo extends Struct {
  external Pointer<Utf8> upload_id;
  external Pointer<Utf8> key;

  @Bool()
  external bool is_prefix;

  external UplinkSystemMetadata system;
  external UplinkCustomMetadata custom;
}

// ---------------------------------------------------------------------------
// Commit upload options
// ---------------------------------------------------------------------------

final class UplinkCommitUploadOptions extends Struct {
  external UplinkCustomMetadata custom_metadata;
}
