import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi/bindings.dart';
import 'ffi/dylib.dart';
import 'ffi/types.dart' as ffi;
import 'exceptions.dart';

/// Singleton access to the native library and bindings.
class Native {
  Native._();

  static final Native instance = Native._();

  late final DynamicLibrary dylib = openUplinkLibrary();
  late final UplinkBindings bindings = UplinkBindings(dylib);
}

/// Shorthand to get the bindings.
UplinkBindings get nativeBindings => Native.instance.bindings;

/// Looks up a native function pointer suitable for use with [NativeFinalizer].
///
/// The C function must accept a single pointer argument. The return type is
/// ignored by the finalizer (safe for functions returning `Pointer<UplinkError>`).
Pointer<NativeFinalizerFunction> lookupFinalizer(String symbolName) {
  return Native.instance.dylib.lookup(symbolName).cast();
}

/// Checks an [ffi.UplinkError] pointer and throws a [StorjException] if
/// the error is non-null. Frees the error after reading.
void checkError(Pointer<ffi.UplinkError> errorPtr) {
  if (errorPtr == nullptr) return;
  final code = errorPtr.ref.code;
  final message = errorPtr.ref.message.toDartString();
  nativeBindings.uplink_free_error(errorPtr);
  throw createStorjException(code, message);
}

/// Converts a Dart [String] to a native UTF-8 string allocated with [malloc].
/// Caller must free the returned pointer.
Pointer<Utf8> toNativeUtf8(String s) => s.toNativeUtf8(allocator: malloc);

/// Converts a native UTF-8 pointer to a Dart string, or returns null if the
/// pointer is [nullptr].
String? fromNativeUtf8OrNull(Pointer<Utf8> ptr) {
  if (ptr == nullptr) return null;
  return ptr.toDartString();
}
