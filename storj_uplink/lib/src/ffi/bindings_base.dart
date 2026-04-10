// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'types.dart';

// ---------------------------------------------------------------------------
// Native function typedefs (C signatures)
// ---------------------------------------------------------------------------

// Access
typedef _uplink_parse_access_C = UplinkAccessResult Function(Pointer<Utf8>);
typedef _uplink_request_access_with_passphrase_C = UplinkAccessResult Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef _uplink_access_satellite_address_C = UplinkStringResult Function(
  Pointer<UplinkAccess>,
);
typedef _uplink_access_serialize_C = UplinkStringResult Function(
  Pointer<UplinkAccess>,
);
typedef _uplink_access_share_C = UplinkAccessResult Function(
  Pointer<UplinkAccess>,
  UplinkPermission,
  Pointer<UplinkSharePrefix>,
  Int,
);
typedef _uplink_access_override_encryption_key_C = Pointer<UplinkError>
    Function(
      Pointer<UplinkAccess>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<UplinkEncryptionKey>,
    );
typedef _uplink_free_string_result_C = Void Function(UplinkStringResult);
typedef _uplink_free_access_result_C = Void Function(UplinkAccessResult);

// Config
typedef _uplink_config_request_access_with_passphrase_C
    = UplinkAccessResult Function(
      UplinkConfig,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
    );
typedef _uplink_config_open_project_C = UplinkProjectResult Function(
  UplinkConfig,
  Pointer<UplinkAccess>,
);

// Project
typedef _uplink_open_project_C = UplinkProjectResult Function(
  Pointer<UplinkAccess>,
);
typedef _uplink_close_project_C = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
);
typedef _uplink_revoke_access_C = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<UplinkAccess>,
);
typedef _uplink_free_project_result_C = Void Function(UplinkProjectResult);

// Error
typedef _uplink_free_error_C = Void Function(Pointer<UplinkError>);

// ---------------------------------------------------------------------------
// Dart function typedefs (Dart signatures)
// ---------------------------------------------------------------------------

// Access
typedef UplinkParseAccess = UplinkAccessResult Function(Pointer<Utf8>);
typedef UplinkRequestAccessWithPassphrase = UplinkAccessResult Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef UplinkAccessSatelliteAddress = UplinkStringResult Function(
  Pointer<UplinkAccess>,
);
typedef UplinkAccessSerialize = UplinkStringResult Function(
  Pointer<UplinkAccess>,
);
typedef UplinkAccessShare = UplinkAccessResult Function(
  Pointer<UplinkAccess>,
  UplinkPermission,
  Pointer<UplinkSharePrefix>,
  int,
);
typedef UplinkAccessOverrideEncryptionKey = Pointer<UplinkError> Function(
  Pointer<UplinkAccess>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<UplinkEncryptionKey>,
);
typedef UplinkFreeStringResult = void Function(UplinkStringResult);
typedef UplinkFreeAccessResult = void Function(UplinkAccessResult);

// Config
typedef UplinkConfigRequestAccessWithPassphrase = UplinkAccessResult Function(
  UplinkConfig,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
);
typedef UplinkConfigOpenProject = UplinkProjectResult Function(
  UplinkConfig,
  Pointer<UplinkAccess>,
);

// Project
typedef UplinkOpenProject = UplinkProjectResult Function(
  Pointer<UplinkAccess>,
);
typedef UplinkCloseProject = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
);
typedef UplinkRevokeAccess = Pointer<UplinkError> Function(
  Pointer<UplinkProject>,
  Pointer<UplinkAccess>,
);
typedef UplinkFreeProjectResult = void Function(UplinkProjectResult);

// Error
typedef UplinkFreeError = void Function(Pointer<UplinkError>);

// Opaque option structs (used only as pointer targets)
final class UplinkMoveObjectOptions extends Opaque {}

final class UplinkUploadObjectMetadataOptions extends Opaque {}

final class UplinkCopyObjectOptions extends Opaque {}

// ---------------------------------------------------------------------------
// Base bindings class
// ---------------------------------------------------------------------------

abstract class UplinkBindingsBase {
  UplinkBindingsBase(this.lib);

  /// The native dynamic library. Accessible to mixins in other files.
  final DynamicLibrary lib;

  // Access
  late final uplink_parse_access =
      lib.lookupFunction<_uplink_parse_access_C, UplinkParseAccess>(
        'uplink_parse_access',
      );

  late final uplink_request_access_with_passphrase = lib.lookupFunction<
    _uplink_request_access_with_passphrase_C,
    UplinkRequestAccessWithPassphrase
  >('uplink_request_access_with_passphrase');

  late final uplink_access_satellite_address = lib.lookupFunction<
    _uplink_access_satellite_address_C,
    UplinkAccessSatelliteAddress
  >('uplink_access_satellite_address');

  late final uplink_access_serialize =
      lib.lookupFunction<_uplink_access_serialize_C, UplinkAccessSerialize>(
        'uplink_access_serialize',
      );

  late final uplink_access_share =
      lib.lookupFunction<_uplink_access_share_C, UplinkAccessShare>(
        'uplink_access_share',
      );

  late final uplink_access_override_encryption_key = lib.lookupFunction<
    _uplink_access_override_encryption_key_C,
    UplinkAccessOverrideEncryptionKey
  >('uplink_access_override_encryption_key');

  late final uplink_free_string_result = lib
      .lookupFunction<_uplink_free_string_result_C, UplinkFreeStringResult>(
        'uplink_free_string_result',
      );

  late final uplink_free_access_result = lib
      .lookupFunction<_uplink_free_access_result_C, UplinkFreeAccessResult>(
        'uplink_free_access_result',
      );

  // Config
  late final uplink_config_request_access_with_passphrase =
      lib.lookupFunction<
        _uplink_config_request_access_with_passphrase_C,
        UplinkConfigRequestAccessWithPassphrase
      >('uplink_config_request_access_with_passphrase');

  late final uplink_config_open_project = lib
      .lookupFunction<_uplink_config_open_project_C, UplinkConfigOpenProject>(
        'uplink_config_open_project',
      );

  // Project
  late final uplink_open_project =
      lib.lookupFunction<_uplink_open_project_C, UplinkOpenProject>(
        'uplink_open_project',
      );

  late final uplink_close_project =
      lib.lookupFunction<_uplink_close_project_C, UplinkCloseProject>(
        'uplink_close_project',
      );

  late final uplink_revoke_access =
      lib.lookupFunction<_uplink_revoke_access_C, UplinkRevokeAccess>(
        'uplink_revoke_access',
      );

  late final uplink_free_project_result = lib.lookupFunction<
    _uplink_free_project_result_C,
    UplinkFreeProjectResult
  >('uplink_free_project_result');

  // Error
  late final uplink_free_error =
      lib.lookupFunction<_uplink_free_error_C, UplinkFreeError>(
        'uplink_free_error',
      );
}
