import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "app.keyboardthemes/platform",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "sharedDirectory":
        // The App Group folder the keyboard extension reads.
        let shared = FileManager.default.containerURL(
          forSecurityApplicationGroupIdentifier: "group.app.keyboardthemes")
        let fallback = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        guard let folder = shared ?? fallback else { return result(nil) }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        result(folder.path)
      case "status":
        // iOS does not tell an app whether its keyboard is turned on.
        result(nil)
      case "openSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
