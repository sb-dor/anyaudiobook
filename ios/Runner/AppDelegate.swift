import Flutter
import UIKit
import background_downloader

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // iOS wakes the app when files have arrived while it was closed. The plug-in does not hear of it by
  // itself in an app with scenes: it registers with the first engine, and there may be none yet.
  override func application(
    _ application: UIApplication,
    handleEventsForBackgroundURLSession identifier: String,
    completionHandler: @escaping () -> Void
  ) {
    if BDPlugin.handleEventsForBackgroundURLSession(
      identifier: identifier, completionHandler: completionHandler)
    {
      return
    }
    super.application(
      application, handleEventsForBackgroundURLSession: identifier,
      completionHandler: completionHandler)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // The channel background_downloader tells through. Without one it makes its own and asks to hear
    // of the end of the engine; there it reads the messenger, which is gone by then, and the app
    // crashes each time it is swiped away (9.8.1, `BDPlugin.detachFromEngine`).
    BDPlugin.backgroundChannel = FlutterMethodChannel(
      name: "com.bbflight.background_downloader.background",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
