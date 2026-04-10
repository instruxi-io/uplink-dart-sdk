import 'dart:ffi';
import 'dart:io';

import 'package:path/path.dart' as path;

/// Loads the uplink-c native library for the current platform.
DynamicLibrary openUplinkLibrary() {
  if (Platform.isAndroid) {
    return DynamicLibrary.open('libuplink.so');
  }
  if (Platform.isIOS || Platform.isMacOS) {
    return DynamicLibrary.open('uplink.framework/uplink');
  }
  if (Platform.isLinux) {
    return _openLinuxLibrary();
  }
  if (Platform.isWindows) {
    return _openWindowsLibrary();
  }
  throw UnsupportedError(
    'Unsupported platform: ${Platform.operatingSystem}',
  );
}

DynamicLibrary _openLinuxLibrary() {
  // Try loading from system path first.
  try {
    return DynamicLibrary.open('libuplink.so');
  } on ArgumentError {
    // Fall through to bundled path.
  }
  // Try loading from the package's bundled location.
  final script = Platform.script.toFilePath();
  final bundled = path.join(path.dirname(script), 'lib', 'libuplink.so');
  return DynamicLibrary.open(bundled);
}

DynamicLibrary _openWindowsLibrary() {
  // Try loading from system path first.
  try {
    return DynamicLibrary.open('uplink.dll');
  } on ArgumentError {
    // Fall through to bundled path.
  }
  // Try loading from the executable's directory.
  final script = Platform.resolvedExecutable;
  final bundled = path.join(path.dirname(script), 'uplink.dll');
  return DynamicLibrary.open(bundled);
}
