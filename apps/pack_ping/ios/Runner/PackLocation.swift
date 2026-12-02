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
  func testNotification(_ placeID: String, completion: @escaping (String) -> Void) {
    do {
      let state = try PackStore.read()
      guard (state["places"] as? [[String: Any]] ?? []).contains(where: { $0["id"] as? String == placeID }) else {
        completion("장소가 삭제됐어요."); return
      }
      let items = PackStore.pending(state, place: placeID)
      guard !items.isEmpty else { completion("모두 완료했어요. 테스트 알림을 보내지 않아요."); return }
      try notify(placeID, items: items, test: true) { error in
        DispatchQueue.main.async {
          completion(error.map { "테스트 알림 오류: \($0.localizedDescription)" } ?? "약 3초 후 테스트 알림이 도착해요. 소리와 진동은 알림 설정을 따라요.")
        }
      }
    } catch { completion("테스트 알림 오류: \(error.localizedDescription)") }
  }
  private func notify(_ placeID: String, items: [[String: Any]], test: Bool, completion: ((Error?) -> Void)? = nil) throws {
    guard !items.isEmpty else { return }
    let state = try PackStore.read()
    let place = (state["places"] as? [[String: Any]] ?? []).first { $0["id"] as? String == placeID }?["name"] as? String ?? "이 장소"
    let content = UNMutableNotificationContent()
    content.title = "\(test ? "[테스트] " : "")\(place)에서 확인할 \(items.count)개"
    content.body = [false, true].compactMap { action -> String? in
      let names = items.filter { ($0["kind"] as? String == "action") == action }
        .compactMap { $0["name"] as? String }
      guard !names.isEmpty else { return nil }
      return "\(action ? "할 일" : "챙길 물건") \(names.count)개: \(names.joined(separator: ", "))"
    }.joined(separator: "\n")
    content.sound = .default
    content.userInfo = ["placeId": placeID, "test": test]
    let trigger = test ? UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false) : nil
    UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "\(test ? "test" : "exit"):\(placeID)", content: content, trigger: trigger), withCompletionHandler: completion)
  }
  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    do {
      let remaining = try PackStore.transition(region.identifier, entering: false)
      try notify(region.identifier, items: remaining, test: false)
    } catch { monitorError = error.localizedDescription }
  }
}
