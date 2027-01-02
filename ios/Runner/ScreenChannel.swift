import Flutter
import UIKit

/// Holds the screen on while Dart asks.
enum ScreenChannel {
  /// Answers Dart's channel for the screen.
  static func register(on messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "dev.kungfood.app/screen", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "keepOn":
        UIApplication.shared.isIdleTimerDisabled = true
        result(nil)
      case "letSleep":
        UIApplication.shared.isIdleTimerDisabled = false
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
