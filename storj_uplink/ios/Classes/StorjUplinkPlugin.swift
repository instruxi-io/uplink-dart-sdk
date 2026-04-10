import Flutter
import UIKit

/// Minimal plugin class required for Flutter iOS plugin registration.
/// All actual work is done via FFI in Dart.
public class StorjUplinkPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        // No method channels needed - this is an FFI plugin.
    }
}
