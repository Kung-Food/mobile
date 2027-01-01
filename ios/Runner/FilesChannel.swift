import Flutter
import Foundation

/// Marks a folder as one that no backup takes, when Dart asks.
enum FilesChannel {
  /// Answers Dart's channel for the app's files.
  static func register(on messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "dev.kungfood.app/files", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup", let path = call.arguments as? String else {
        return result(FlutterMethodNotImplemented)
      }
      var folder = URL(fileURLWithPath: path, isDirectory: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      do {
        try folder.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "failed", message: nil, details: nil))
      }
    }
  }
}
