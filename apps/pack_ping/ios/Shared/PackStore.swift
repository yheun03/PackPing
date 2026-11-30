import Foundation
import Darwin

// Both targets use the same App Group file and inter-process advisory lock.
// No widget snapshot is written back over a newer app revision.
enum PackStore {
  static let group = "group.com.packping.packPing"
  static func container() throws -> URL {
    guard let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else {
      throw NSError(domain: "PackPing", code: 1, userInfo: [NSLocalizedDescriptionKey: "App Group 공유 저장소에 접근할 수 없습니다. 서명과 entitlement를 확인하세요."])
    }
    return url
  }
  static func locked<T>(_ work: (URL) throws -> T) throws -> T {
    let directory = try container()
    let descriptor = open(directory.appendingPathComponent("state.lock").path, O_CREAT | O_RDWR, S_IRUSR | S_IWUSR)
    guard descriptor >= 0 else { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
    defer { flock(descriptor, LOCK_UN); close(descriptor) }
    guard flock(descriptor, LOCK_EX) == 0 else { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
    return try work(directory)
  }
  static func readAt(_ dir: URL) throws -> [String: Any] {
    let file = dir.appendingPathComponent("checklist.json")
    if !FileManager.default.fileExists(atPath: file.path) {
      return ["schema": 1, "revision": 0, "places": [], "items": []]
    }
    let data = try Data(contentsOf: file)
    guard let state = try JSONSerialization.jsonObject(with: data) as? [String: Any], state["schema"] as? Int == 1 else {
      throw NSError(domain: "PackPing", code: 2, userInfo: [NSLocalizedDescriptionKey: "저장 형식을 읽을 수 없습니다."])
    }
    return state
  }
  static func write(_ state: [String: Any], to dir: URL) throws {
    let file = dir.appendingPathComponent("checklist.json")
    try JSONSerialization.data(withJSONObject: state).write(to: file, options: .atomic)
    try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: file.path)
    var url = file
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try url.setResourceValues(values)
  }
  static func read() throws -> [String: Any] { try locked { try readAt($0) } }
  static func save(expected: Int, json: String) throws -> Bool {
    try locked { dir in
      let current = try readAt(dir)
      guard current["revision"] as? Int == expected else { return false }
      guard let data = json.data(using: .utf8),
        let state = try JSONSerialization.jsonObject(with: data) as? [String: Any],
        state["schema"] as? Int == 1, state["revision"] as? Int == expected + 1 else {
        throw NSError(domain: "PackPing", code: 3)
      }
      try write(state, to: dir)
      let outsideFile = dir.appendingPathComponent("outside.json")
      if FileManager.default.fileExists(atPath: outsideFile.path) {
        let ids = Set((state["places"] as? [[String: Any]] ?? []).compactMap { $0["id"] as? String })
        let outside = try JSONSerialization.jsonObject(with: Data(contentsOf: outsideFile)) as? [String: Bool] ?? [:]
        try JSONSerialization.data(withJSONObject: outside.filter { ids.contains($0.key) }).write(to: outsideFile, options: .atomic)
      }
      return true
    }
  }
  static func complete(_ id: String) throws {
    try locked { dir in
      var state = try readAt(dir)
      var items = state["items"] as? [[String: Any]] ?? []
      guard let n = items.firstIndex(where: { $0["id"] as? String == id }), items[n]["done"] as? Bool != true else { return }
      items[n]["done"] = true
      state["items"] = items
      state["revision"] = (state["revision"] as? Int ?? 0) + 1
      try write(state, to: dir)
    }
  }
  static func pending(_ state: [String: Any], place: String? = nil) -> [[String: Any]] {
    (state["items"] as? [[String: Any]] ?? []).filter {
      $0["done"] as? Bool != true && (place == nil || $0["placeId"] as? String == place)
    }
  }
  static func transition(_ id: String, entering: Bool) throws -> [[String: Any]] {
    try locked { dir in
      let state = try readAt(dir)
      guard (state["places"] as? [[String: Any]] ?? []).contains(where: {
        $0["id"] as? String == id && $0["enabled"] as? Bool == true
      }) else { return [] }
      let file = dir.appendingPathComponent("outside.json")
      var outside: [String: Bool] = [:]
      if FileManager.default.fileExists(atPath: file.path) {
        outside = try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Bool] ?? [:]
      }
      let duplicate = outside[id] == true
      outside[id] = !entering
      let ids = Set((state["places"] as? [[String: Any]] ?? []).compactMap { $0["id"] as? String })
      outside = outside.filter { ids.contains($0.key) }
      try JSONSerialization.data(withJSONObject: outside).write(to: file, options: .atomic)
      return entering || duplicate ? [] : pending(state, place: id)
    }
  }
}
