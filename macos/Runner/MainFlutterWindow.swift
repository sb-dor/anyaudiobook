import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var workActivity: WorkActivity?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    // The smallest window the pages are laid out for on a computer.
    self.contentMinSize = NSSize(width: 360, height: 480)

    RegisterGeneratedPlugins(registry: flutterViewController)
    workActivity = WorkActivity(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Keeps macOS from slowing the app down in the background while sentences are made: see
/// lib/narration/data/work_activity.dart.
private final class WorkActivity {
  private var activity: NSObjectProtocol?

  init(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "anyaudiobook/work_activity", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "begin":
        self?.begin()
        result(nil)
      case "end":
        self?.end()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func begin() {
    guard activity == nil else { return }
    // Does not keep the Mac awake: only this app at full speed.
    activity = ProcessInfo.processInfo.beginActivity(
      options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
      reason: "Making sentences ready to listen to")
  }

  private func end() {
    guard let activity else { return }
    ProcessInfo.processInfo.endActivity(activity)
    self.activity = nil
  }
}
