import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    OpenRequests.shared.register(
      with: flutterViewController.registrar(forPlugin: "OpenRequests"))
    registerWindowAppearance(
      flutterViewController.registrar(forPlugin: "WindowAppearance").messenger)

    super.awakeFromNib()
  }

  /// The app's Theme setting for what macOS draws: the title bar, the
  /// menus and the system's dialogs. `setAppearance` takes "light", "dark"
  /// or "system" (`lib/platform/window_appearance.dart`); without it they
  /// follow the Mac's appearance, a dark title bar over a light window.
  private func registerWindowAppearance(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "eu.nagylzs.tessera_studio/window", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "setAppearance" else {
          result(FlutterMethodNotImplemented)
          return
        }
        switch call.arguments as? String {
        case "light": NSApp.appearance = NSAppearance(named: .aqua)
        case "dark": NSApp.appearance = NSAppearance(named: .darkAqua)
        default: NSApp.appearance = nil  // the system's
        }
        result(nil)
      }
  }
}
