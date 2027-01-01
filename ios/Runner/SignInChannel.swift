import AuthenticationServices
import Flutter
import UIKit

/// Opens the sign-in page in the system's sheet when Dart asks, and answers with the redirect.
final class SignInChannel: NSObject, ASWebAuthenticationPresentationContextProviding {
  private var session: ASWebAuthenticationSession?

  /// Answers Dart's channel for the sign-in page.
  func register(on messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "dev.kungfood.app/sign_in", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "open": self?.openSignInPage(call.arguments as? String, result)
      // The sheet does not outlive the app, so no answer is ever left over.
      case "takeRedirect": result(nil)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Gives the window the sheet is shown over.
  func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    return scenes.compactMap { $0.keyWindow }.first ?? ASPresentationAnchor()
  }

  /// Opens the page, unless one is open; a closed sheet answers nil.
  private func openSignInPage(_ address: String?, _ result: @escaping FlutterResult) {
    guard session == nil else { return result(FlutterError(code: "busy", message: nil, details: nil)) }
    let failed = FlutterError(code: "failed", message: nil, details: nil)
    guard let address, let url = URL(string: address) else { return result(failed) }
    // `start()` may return false and still call the handler.
    var isAnswered = false
    let answer: FlutterResult = { value in
      if isAnswered { return }
      isAnswered = true
      result(value)
    }
    let done: (URL?, Error?) -> Void = { [weak self] redirect, error in
      self?.session = nil
      if let redirect { return answer(redirect.absoluteString) }
      let closed = (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin
      answer(closed ? nil : failed)
    }
    let started: ASWebAuthenticationSession
    if #available(iOS 17.4, *) {
      started = ASWebAuthenticationSession(
        url: url, callback: .customScheme("dev.kungfood.app"), completionHandler: done)
    } else {
      started = ASWebAuthenticationSession(
        url: url, callbackURLScheme: "dev.kungfood.app", completionHandler: done)
    }
    // Not ephemeral: a sign-in the browser already has is used.
    started.presentationContextProvider = self
    session = started
    if !started.start() {
      session = nil
      answer(failed)
    }
  }
}
