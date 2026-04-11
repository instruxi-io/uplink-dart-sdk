import 'dart:ffi';

import 'ffi/types.dart' as ffi;
import 'access.dart';
import 'native_helper.dart';

// Re-export extension files so existing `import 'project.dart'` still works.
export 'project_buckets.dart';
export 'project_objects.dart';
export 'project_transfer.dart';
export 'project_multipart.dart';

/// A project represents a connection to a specific Storj project on a
/// satellite. Use it to manage buckets and objects.
///
/// Obtain a [Project] by calling [Access.openProject].
class Project {
  Project(this._ptr);

  final Pointer<ffi.UplinkProject> _ptr;
  bool _closed = false;

  /// Exposes the native pointer for use in extension methods.
  ///
  /// Throws [StateError] if the project has been closed.
  Pointer<ffi.UplinkProject> get nativePtr {
    ensureOpen();
    return _ptr;
  }

  /// Throws [StateError] if the project has been closed.
  void ensureOpen() {
    if (_closed) throw StateError('Project has been closed');
  }

  // -----------------------------------------------------------------------
  // Access revocation
  // -----------------------------------------------------------------------

  /// Revokes the given access grant, preventing it from being used.
  void revokeAccess(Access access) {
    ensureOpen();
    final err = nativeBindings.uplink_revoke_access(_ptr, access.nativePtr);
    checkError(err);
  }

  // -----------------------------------------------------------------------
  // Lifecycle
  // -----------------------------------------------------------------------

  /// Closes the project connection and releases native resources.
  ///
  /// If the underlying close fails, the project is still marked closed
  /// to avoid double-close attempts on the native handle.
  void close() {
    if (_closed) return;
    _closed = true;
    final errPtr = nativeBindings.uplink_close_project(_ptr);
    // Always swallow close errors — the handle is consumed regardless.
    if (errPtr != nullptr) {
      nativeBindings.uplink_free_error(errPtr);
    }
  }
}
