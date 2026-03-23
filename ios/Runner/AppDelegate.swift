import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let controller = window?.rootViewController as? FlutterViewController {
      let storageChannel = FlutterMethodChannel(
        name: "unishare/storage",
        binaryMessenger: controller.binaryMessenger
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
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
