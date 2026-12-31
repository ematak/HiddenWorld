import AppTrackingTransparency
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets notifications show while the game is open, too.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KayipEserTracking") {
      addTrackingChannel(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KayipEserFiles") {
      addFilesChannel(messenger: registrar.messenger())
    }
  }

  // Downloaded cities stay out of the iCloud backup: they can be downloaded
  // again (see lib/features/city_packs/data/pack_library.dart).
  private func addFilesChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "kayip_eser/files", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      var url = URL(fileURLWithPath: path)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      do {
        try url.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "backup", message: error.localizedDescription, details: nil))
      }
    }
  }

  // Apple's tracking window, asked for before any ad is requested
  // (see lib/features/monetization/data/tracking_permission.dart).
  private func addTrackingChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "kayip_eser/tracking", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "ask", let self = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.askTracking(triesLeft: 5) { result(nil) }
    }
  }

  // iOS shows the window only while the app is active, and otherwise answers
  // "not determined" without showing it: wait for the app, and try again.
  private func askTracking(triesLeft: Int, done: @escaping () -> Void) {
    guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined, triesLeft > 0 else {
      done()
      return
    }
    guard UIApplication.shared.applicationState == .active else {
      var observer: NSObjectProtocol?
      observer = NotificationCenter.default.addObserver(
        forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
      ) { [weak self] _ in
        if let observer = observer { NotificationCenter.default.removeObserver(observer) }
        self?.askTracking(triesLeft: triesLeft, done: done)
      }
      return
    }
    // A moment for the first picture of the game to be on screen.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
      ATTrackingManager.requestTrackingAuthorization { [weak self] _ in
        DispatchQueue.main.async {
          self?.askTracking(triesLeft: triesLeft - 1, done: done)
        }
      }
    }
  }
}
