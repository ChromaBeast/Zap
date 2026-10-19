import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    AppDelegate.runDesktopSelfCheckIfRequested()
    AppDelegate.acquireInstanceLock()
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.minSize = NSSize(width: 700, height: 520)
    self.setFrameAutosaveName("ZapMainWindow")

    RegisterGeneratedPlugins(registry: flutterViewController)
    (NSApp.delegate as? AppDelegate)?.registerDesktopChannels(flutterViewController)

    super.awakeFromNib()
  }
}
