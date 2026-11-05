import Cocoa
import FlutterMacOS
import Security
import Darwin

@main
class AppDelegate: FlutterAppDelegate {
  private var desktopChannel: FlutterMethodChannel?
  private var restartChannel: FlutterMethodChannel?
  private var transferActivity: NSObjectProtocol?
  private var updateHandoff = false
  private var appearanceObservation: NSKeyValueObservation?
  private var quitting = false

  private static var instanceLock: Int32 = -1

  static func acquireInstanceLock() {
    do {
      let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("com.sheersh.zap", isDirectory: true)
      try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true,
                                            attributes: [.posixPermissions: 0o700])
      let descriptor = Darwin.open(root.appendingPathComponent("desktop-instance.lock").path,
                                   O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0o600)
      guard descriptor >= 0 else { throw NSError(domain: "ZapInstance", code: Int(errno)) }
      if flock(descriptor, LOCK_EX | LOCK_NB) != 0 {
        let reason = errno
        Darwin.close(descriptor)
        guard reason == EWOULDBLOCK else { throw NSError(domain: "ZapInstance", code: Int(reason)) }
        if let identifier = Bundle.main.bundleIdentifier {
          NSRunningApplication.runningApplications(withBundleIdentifier: identifier)
            .first { $0.processIdentifier != getpid() && !$0.isTerminated }?
            .activate(options: [.activateAllWindows, .activateIgnoringOtherApps])
        }
        exit(0)
      }
      // Keep the lock until process exit; helpers must not inherit it.
      instanceLock = descriptor
    } catch {
      fputs("Zap could not reserve its app state for this process.\n", stderr)
      exit(1)
    }
  }

  static func runDesktopSelfCheckIfRequested() {
    if ProcessInfo.processInfo.arguments.contains("--zap-self-check") ||
        ProcessInfo.processInfo.arguments.contains("--zap-check-keychain") {
      guard let task = SecTaskCreateFromSelf(nil),
            SecTaskCopyValueForEntitlement(task,
              "com.apple.security.files.user-selected.read-write" as CFString, nil) as? Bool == true else {
        fputs("Zap file-picker self-check failed: user-selected read/write entitlement missing.\n", stderr)
        exit(1)
      }
      // Test only this app's own storage using disposable, non-secret bytes.
      let service = "com.sheersh.zap.release-check." + UUID().uuidString
      let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccount as String: "release-check",
        kSecUseDataProtectionKeychain as String: Bundle.main.object(forInfoDictionaryKey: "ZapKeychainBackend") as? String != "login",
      ]
      var item = query
      item[kSecValueData as String] = Data([0])
      item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
      let added = SecItemAdd(item as CFDictionary, nil)
      var read = query
      read[kSecReturnData as String] = true
      var stored: CFTypeRef?
      let loaded = added == errSecSuccess ? SecItemCopyMatching(read as CFDictionary, &stored) : added
      let deleted = added == errSecSuccess ? SecItemDelete(query as CFDictionary) : added
      let status = loaded != errSecSuccess ? loaded : deleted
      if status != errSecSuccess {
        fputs("Zap secure Keychain check failed (\(status)). Build through scripts/build_macos.py or use a provisioned Keychain-enabled signature.\n", stderr)
      }
      exit(status == errSecSuccess ? 0 : 1)
    }
  }

  func registerDesktopChannels(_ controller: FlutterViewController) {
    let messenger = controller.engine.binaryMessenger
    desktopChannel = FlutterMethodChannel(name: "zap/macos", binaryMessenger: messenger)
    desktopChannel?.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "show":
        self.showWindow()
        result(nil)
      case "setTransferActive":
        self.setTransferActive(args["active"] as? Bool ?? false)
        result(nil)
      case "installUpdate":
        guard let path = args["path"] as? String else {
          result(FlutterError(code: "invalid_update", message: "Update path is missing.", details: nil))
          return
        }
        self.stageUpdate(URL(fileURLWithPath: path), result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    restartChannel = FlutterMethodChannel(name: "com.example.zap/app_restart", binaryMessenger: messenger)
    restartChannel?.setMethodCallHandler { [weak self] call, result in
      guard call.method == "relaunchApp" else { result(FlutterMethodNotImplemented); return }
      self?.relaunch(result: result)
    }
    installZapMenus()
    installDockIconTheme()
  }

  // The bundled icon is a light tile; while Zap runs in a dark appearance the
  // Dock shows the dark-tile variant instead (nil restores the bundle icon).
  private func installDockIconTheme() {
    updateDockIcon()
    appearanceObservation = NSApp.observe(\.effectiveAppearance) { [weak self] _, _ in
      self?.updateDockIcon()
    }
  }

  private func updateDockIcon() {
    let dark = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    NSApp.applicationIconImage = dark ? NSImage(named: "AppIconDark") : nil
  }

  // Menu-bar commands; they only forward to Flutter, which owns navigation.
  private func installZapMenus() {
    guard let main = NSApp.mainMenu else { return }
    if let prefs = main.items.first?.submenu?.items.first(where: { $0.keyEquivalent == "," }) {
      prefs.target = self
      prefs.action = #selector(menuOpenSettings)
    }
    func item(_ title: String, _ action: Selector, _ key: String) -> NSMenuItem {
      let entry = NSMenuItem(title: title, action: action, keyEquivalent: key)
      entry.target = self
      return entry
    }
    let file = NSMenu(title: "File")
    file.addItem(item("Send Files…", #selector(menuSendFiles), "o"))
    file.addItem(.separator())
    file.addItem(NSMenuItem(title: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"))
    let go = NSMenu(title: "Go")
    for (index, title) in ["Home", "Friends", "History"].enumerated() {
      let entry = item(title, #selector(menuNavigate(_:)), String(index + 1))
      entry.tag = index
      go.addItem(entry)
    }
    // Sit before the Window menu, after Edit and View, as macOS apps do.
    let windowIndex = main.items.firstIndex { $0.submenu === NSApp.windowsMenu } ?? main.items.count
    for menu in [file, go].reversed() {
      let holder = NSMenuItem(title: menu.title, action: nil, keyEquivalent: "")
      holder.submenu = menu
      main.insertItem(holder, at: menu === file ? 1 : windowIndex)
    }
  }

  @objc private func menuNavigate(_ sender: NSMenuItem) {
    showWindow()
    desktopChannel?.invokeMethod("navigate", arguments: ["index": sender.tag])
  }

  @objc private func menuSendFiles() {
    showWindow()
    desktopChannel?.invokeMethod("sendFiles", arguments: nil)
  }

  @objc private func menuOpenSettings() {
    showWindow()
    desktopChannel?.invokeMethod("openSettings", arguments: nil)
  }

  private func showWindow() {
    NSApp.activate(ignoringOtherApps: true)
    NSApp.windows.first { $0.contentViewController is FlutterViewController }?.makeKeyAndOrderFront(nil)
  }

  private func setTransferActive(_ active: Bool) {
    if active && transferActivity == nil {
      transferActivity = ProcessInfo.processInfo.beginActivity(
        options: [.userInitiated, .idleSystemSleepDisabled],
        reason: "Zap file transfer is active")
    } else if !active, let activity = transferActivity {
      ProcessInfo.processInfo.endActivity(activity)
      transferActivity = nil
    }
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return false
  }

  override func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    showWindow()
    return true
  }

  override func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    if updateHandoff { return .terminateNow }
    if quitting { return .terminateCancel }
    if transferActivity != nil {
      let alert = NSAlert()
      alert.messageText = "A transfer is still running"
      alert.informativeText = "Quitting Zap will interrupt it. Keep Zap open to finish the transfer."
      alert.addButton(withTitle: "Keep transferring")
      alert.addButton(withTitle: "Quit Zap")
      if alert.runModal() != .alertSecondButtonReturn { return .terminateCancel }
    }
    guard let channel = desktopChannel else { return .terminateNow }
    quitting = true
    channel.invokeMethod("prepareToQuit", arguments: nil) { response in
      self.quitting = false
      NSApp.reply(toApplicationShouldTerminate: !(response is FlutterError))
    }
    return .terminateLater
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }

  private func run(_ executable: String, _ args: [String]) throws -> String {
    let process = Process()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = args
    process.standardOutput = output
    process.standardError = FileHandle.nullDevice
    try process.run()
    let bytes = output.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
      throw NSError(domain: "ZapUpdater", code: Int(process.terminationStatus))
    }
    return String(data: bytes, encoding: .utf8) ?? ""
  }

  private func stageUpdate(_ archive: URL, result: @escaping FlutterResult) {
    let target = Bundle.main.bundleURL.resolvingSymlinksInPath()
    let parent = target.deletingLastPathComponent()
    guard transferActivity == nil else {
      result(FlutterError(code: "transfer_active", message: "Wait for transfers to finish.", details: nil))
      return
    }
    let readOnly = (try? parent.resourceValues(forKeys: [.volumeIsReadOnlyKey]))?.volumeIsReadOnly ?? true
    guard !readOnly && FileManager.default.isWritableFile(atPath: parent.path) else {
      result(FlutterError(code: "read_only_installation", message: "Move Zap to a writable Applications folder before updating.", details: nil))
      return
    }
    // Extract/codesign checks can take seconds; keep Flutter's main thread responsive.
    DispatchQueue.global(qos: .userInitiated).async {
      let staging = FileManager.default.temporaryDirectory.appendingPathComponent("zap-staging-\(UUID().uuidString)")
      do {
        let entries = try self.run("/usr/bin/unzip", ["-Z", "-1", archive.path]).split(separator: "\n")
        guard !entries.isEmpty && entries.allSatisfy({ entry in
          !entry.hasPrefix("/") && !entry.split(separator: "/").contains("..") &&
            (entry.hasPrefix("Zap.app/") || entry == "Zap.app/" || entry.hasPrefix("__MACOSX/"))
        }) else { throw NSError(domain: "ZapUpdater", code: 1) }
        try FileManager.default.createDirectory(at: staging, withIntermediateDirectories: true)
        _ = try self.run("/usr/bin/ditto", ["-x", "-k", archive.path, staging.path])
        let app = staging.appendingPathComponent("Zap.app")
        guard let bundle = Bundle(url: app), bundle.bundleIdentifier == Bundle.main.bundleIdentifier,
              let executable = bundle.executableURL,
              FileManager.default.isExecutableFile(atPath: executable.path) else {
          throw NSError(domain: "ZapUpdater", code: 2)
        }
        let incoming = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
        let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
        let nextBuild = Int(bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0") ?? 0
        let oldBuild = Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0") ?? 0
        let order = incoming.compare(current, options: .numeric)
        guard order == .orderedDescending || (order == .orderedSame && nextBuild > oldBuild) else {
          throw NSError(domain: "ZapUpdater", code: 3)
        }
        _ = try self.run("/usr/bin/codesign", ["--verify", "--deep", "--strict", app.path])
        guard let helper = Bundle.main.url(forResource: "zap-macos-updater", withExtension: "sh") else {
          throw NSError(domain: "ZapUpdater", code: 4)
        }
        // Copy the helper outside the app bundle that it is about to replace.
        let helperCopy = staging.appendingPathComponent("install.sh")
        try FileManager.default.copyItem(at: helper, to: helperCopy)
        DispatchQueue.main.async {
          do {
            guard self.transferActivity == nil else { throw NSError(domain: "ZapUpdater", code: 5) }
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/sh")
            process.arguments = [helperCopy.path, app.path, target.path, String(ProcessInfo.processInfo.processIdentifier)]
            process.standardInput = FileHandle.nullDevice
            process.standardOutput = FileHandle.nullDevice
            process.standardError = FileHandle.nullDevice
            try process.run()
            self.updateHandoff = true
            result(true)
            NSApp.terminate(nil)
          } catch {
            try? FileManager.default.removeItem(at: staging)
            result(FlutterError(code: "update_install_failed", message: "Could not start the update installer.", details: nil))
          }
        }
      } catch {
        try? FileManager.default.removeItem(at: staging)
        DispatchQueue.main.async {
          result(FlutterError(code: "invalid_update", message: "The downloaded Mac update could not be verified.", details: nil))
        }
      }
    }
  }

  private func relaunch(result: @escaping FlutterResult) {
    do {
      let process = Process()
      process.executableURL = URL(fileURLWithPath: "/bin/sh")
      process.arguments = ["-c", "sleep 1; /usr/bin/open -n -- \"$1\"", "zap-relaunch", Bundle.main.bundlePath]
      process.standardOutput = FileHandle.nullDevice
      process.standardError = FileHandle.nullDevice
      try process.run()
      result(true)
      updateHandoff = true
      NSApp.terminate(nil)
    } catch { result(false) }
  }
}
