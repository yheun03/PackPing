import Flutter
import UIKit
import WidgetKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var location: PackLocation?
  private var channel: FlutterMethodChannel?
  override func application(_ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    location = PackLocation()
    location?.sync()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  override func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    completionHandler([.banner, .list, .sound])
  }
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PackPingNative")!
    channel = FlutterMethodChannel(name: "pack_ping/native", binaryMessenger: registrar.messenger())
    channel?.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      do {
        switch call.method {
        case "read":
          let bytes = try JSONSerialization.data(withJSONObject: PackStore.read())
          result(String(data: bytes, encoding: .utf8))
        case "save":
          guard let args = call.arguments as? [String: Any], let expected = args["expected"] as? Int,
            let json = args["json"] as? String else { result(FlutterError(code: "arguments", message: "저장 인수가 없습니다.", details: nil)); return }
          let saved = try PackStore.save(expected: expected, json: json)
          if saved {
            WidgetCenter.shared.reloadAllTimelines()
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            self.location?.sync()
          }
          result(saved)
        case "status": self.location?.sync(); self.location?.status { result($0) }
        case "notificationPermission":
          UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { allowed, _ in
            DispatchQueue.main.async { result(allowed) }
          }
        case "notificationSettings":
          if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
          result(nil)
        case "testNotification":
          guard let args = call.arguments as? [String: Any], let id = args["placeId"] as? String else {
            result(FlutterError(code: "arguments", message: "장소가 없습니다.", details: nil)); return
          }
          self.location?.testNotification(id) { result($0) }
        case "permissions": self.location?.request(); self.location?.status { result($0) }
        default: result(FlutterMethodNotImplemented)
        }
      } catch { result(FlutterError(code: "storage", message: error.localizedDescription, details: nil)) }
    }
  }
}
