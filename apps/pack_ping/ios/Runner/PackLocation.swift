import UIKit

import CoreLocation
import UserNotifications

final class PackLocation: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var requesting = false
  private var monitorError: String?
  override init() { super.init(); manager.delegate = self }
  func request() {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    requesting = true
    switch manager.authorizationStatus {
    case .notDetermined: manager.requestWhenInUseAuthorization()
    case .authorizedWhenInUse: manager.requestAlwaysAuthorization()
    default:
      requesting = false
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
    }
  }
  func status(_ result: @escaping (String) -> Void) {
    UNUserNotificationCenter.current().getNotificationSettings { settings in
      DispatchQueue.main.async {
        let location = self.manager.authorizationStatus == .authorizedAlways
        let notification = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
        result("위치 항상 허용: \(location ? "켜짐" : "꺼짐"), 알림: \(notification ? "켜짐" : "꺼짐")" +
          (self.monitorError.map { "\n위치 감시 오류: \($0)" } ?? ""))
      }
    }
  }
  func sync() {
    guard CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else {
      monitorError = "이 기기는 영역 감시를 지원하지 않습니다."; return
    }
    do {
      let state = try PackStore.read()
      let places = (state["places"] as? [[String: Any]] ?? []).filter {
        $0["enabled"] as? Bool == true && $0["lat"] is NSNumber && $0["lng"] is NSNumber
      }
      let desired = manager.authorizationStatus == .authorizedAlways ? places : []
      var unchangedIDs = Set<String>()
      for region in manager.monitoredRegions {
        let matching = desired.first { $0["id"] as? String == region.identifier }
        if let matching = matching, let circle = region as? CLCircularRegion,
          circle.center.latitude == (matching["lat"] as? NSNumber)?.doubleValue,
          circle.center.longitude == (matching["lng"] as? NSNumber)?.doubleValue,
          circle.radius == (matching["radius"] as? NSNumber)?.doubleValue {
          unchangedIDs.insert(region.identifier); continue
        }
        manager.stopMonitoring(for: region)
      }
      for place in desired.prefix(20) {
        guard let id = place["id"] as? String,
          let lat = (place["lat"] as? NSNumber)?.doubleValue,
          let lng = (place["lng"] as? NSNumber)?.doubleValue,
          let radius = (place["radius"] as? NSNumber)?.doubleValue else { continue }
        if unchangedIDs.contains(id) { continue }
        let region = CLCircularRegion(center: CLLocationCoordinate2D(latitude: lat, longitude: lng), radius: radius, identifier: id)
        region.notifyOnEntry = true; region.notifyOnExit = true
        manager.startMonitoring(for: region)
        manager.requestState(for: region)
      }
    } catch { monitorError = error.localizedDescription }
  }
  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    if requesting && manager.authorizationStatus == .authorizedWhenInUse {
      requesting = false; manager.requestAlwaysAuthorization()
    }
    sync()
  }
  func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
    monitorError = error.localizedDescription
  }
  func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
    _ = try? PackStore.transition(region.identifier, entering: true)
  }
  func locationManager(_ manager: CLLocationManager, didDetermineState state: CLRegionState, for region: CLRegion) {
    if state == .inside { _ = try? PackStore.transition(region.identifier, entering: true) }
  }
  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    do {
      let remaining = try PackStore.transition(region.identifier, entering: false)
      guard let first = remaining.first, let name = first["name"] as? String else { return }
      let content = UNMutableNotificationContent()
      content.title = "\(name)\(remaining.count > 1 ? " 외 \(remaining.count - 1)개" : "") 챙겼어요?"
      content.body = remaining.compactMap { $0["name"] as? String }.joined(separator: ", ")
      content.sound = .default
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "exit:\(region.identifier)", content: content, trigger: nil))
    } catch { monitorError = error.localizedDescription }
  }
}
