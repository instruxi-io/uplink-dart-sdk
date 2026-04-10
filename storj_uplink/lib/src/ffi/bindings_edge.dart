// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'types.dart';
import 'bindings_base.dart';

// ---------------------------------------------------------------------------
// Native function typedefs (C signatures)
// ---------------------------------------------------------------------------

// Edge
typedef _edge_register_access_C = EdgeCredentialsResult Function(
  EdgeConfig,
  Pointer<UplinkAccess>,
  Pointer<EdgeRegisterAccessOptions>,
);
typedef _edge_join_share_url_C = UplinkStringResult Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<EdgeShareURLOptions>,
);
typedef _edge_free_credentials_result_C = Void Function(
  EdgeCredentialsResult,
);
typedef _edge_free_credentials_C = Void Function(Pointer<EdgeCredentials>);

// ---------------------------------------------------------------------------
// Dart function typedefs (Dart signatures)
// ---------------------------------------------------------------------------

// Edge
typedef EdgeRegisterAccess = EdgeCredentialsResult Function(
  EdgeConfig,
  Pointer<UplinkAccess>,
  Pointer<EdgeRegisterAccessOptions>,
);
typedef EdgeJoinShareUrl = UplinkStringResult Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<EdgeShareURLOptions>,
);
typedef EdgeFreeCredentialsResult = void Function(EdgeCredentialsResult);
typedef EdgeFreeCredentials = void Function(Pointer<EdgeCredentials>);

// ---------------------------------------------------------------------------
// Edge bindings mixin
// ---------------------------------------------------------------------------

mixin EdgeBindings on UplinkBindingsBase {
  // Edge
  late final edge_register_access =
      lib.lookupFunction<_edge_register_access_C, EdgeRegisterAccess>(
        'edge_register_access',
      );

  late final edge_join_share_url =
      lib.lookupFunction<_edge_join_share_url_C, EdgeJoinShareUrl>(
        'edge_join_share_url',
      );

  late final edge_free_credentials_result = lib.lookupFunction<
    _edge_free_credentials_result_C,
    EdgeFreeCredentialsResult
  >('edge_free_credentials_result');

  late final edge_free_credentials =
      lib.lookupFunction<_edge_free_credentials_C, EdgeFreeCredentials>(
        'edge_free_credentials',
      );
}
