import Flutter
import UIKit
import UserNotifications
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var backgroundTasks = [String: UIBackgroundTaskIdentifier]()
  private var foregroundChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()

    let storageChannel = FlutterMethodChannel(
      name: "zap/storage",
      binaryMessenger: messenger
    )
    storageChannel.setMethodCallHandler { call, result in
      guard call.method == "availableBytes" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let args = call.arguments as? [String: Any],
        let path = args["path"] as? String
      else {
        result(
          FlutterError(
            code: "invalid-argument",
            message: "Missing path",
            details: nil
          )
        )
        return
      }
      do {
        let url = URL(fileURLWithPath: path)
        let values = try url.resourceValues(
          forKeys: [.volumeAvailableCapacityForImportantUsageKey]
        )
        if let bytes = values.volumeAvailableCapacityForImportantUsage {
          result(bytes)
        } else {
          result(nil)
        }
      } catch {
        result(
          FlutterError(
            code: "storage-error",
            message: error.localizedDescription,
            details: nil
          )
        )
      }
    }

    let channel = FlutterMethodChannel(
      name: "zap/foreground_service",
      binaryMessenger: messenger
    )
    foregroundChannel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "start":
        let taskId = UUID().uuidString
        var bgTaskId: UIBackgroundTaskIdentifier = .invalid
        bgTaskId = UIApplication.shared.beginBackgroundTask(withName: "ZapTransfer-\(taskId)") { [weak self] in
          guard let self = self else { return }
          UIApplication.shared.endBackgroundTask(bgTaskId)
          self.backgroundTasks.removeValue(forKey: taskId)
          // Notify Dart that this task expired so it can reset its internal counter
          DispatchQueue.main.async {
            self.foregroundChannel?.invokeMethod("onExpired", arguments: taskId)
          }
        }
        if bgTaskId != .invalid {
          self.backgroundTasks[taskId] = bgTaskId
          result(taskId)
        } else {
          result(nil)
        }
      case "stop":
        if let args = call.arguments as? [String: Any],
           let taskId = args["taskId"] as? String,
           let bgTaskId = self.backgroundTasks[taskId] {
          UIApplication.shared.endBackgroundTask(bgTaskId)
          self.backgroundTasks.removeValue(forKey: taskId)
          result(true)
        } else {
          for bgTaskId in self.backgroundTasks.values {
            UIApplication.shared.endBackgroundTask(bgTaskId)
          }
          self.backgroundTasks.removeAll()
          result(true)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
