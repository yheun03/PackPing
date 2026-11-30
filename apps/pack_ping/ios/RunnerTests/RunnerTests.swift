import Testing
@testable import Runner
import Foundation

@Suite(.serialized)
struct RunnerTests {
  private var fixture: [String: Any] {
    ["schema": 1, "revision": 1,
      "places": [["id": "home", "name": "집", "enabled": true], ["id": "cafe", "name": "카페", "enabled": true]],
      "items": [
        ["id": "laptop", "name": "노트북", "placeId": "home", "done": false],
        ["id": "badge", "name": "사원증", "placeId": "home", "done": false],
        ["id": "charger", "name": "충전기", "placeId": "cafe", "done": false]]]
  }
  @Test func placeFilterIsIndependentOfDate() {
    let remaining = PackStore.pending(fixture, place: "home")
    #expect(remaining.count == 2)
    #expect(remaining.allSatisfy { $0["placeId"] as? String == "home" })
  }
  // Uses the signed test host's real App Group. Run on a clean simulator.
  @Test func sharedFileCompletionAndDuplicateExit() throws {
    let previous = try PackStore.read()
    try PackStore.locked { dir in
      try PackStore.write(fixture, to: dir)
      try? FileManager.default.removeItem(at: dir.appendingPathComponent("outside.json"))
    }
    defer { try? PackStore.locked { dir in
      try PackStore.write(previous, to: dir)
      try? FileManager.default.removeItem(at: dir.appendingPathComponent("outside.json"))
    } }
    try PackStore.complete("laptop")
    try PackStore.complete("laptop")
    let state = try PackStore.read()
    #expect(state["revision"] as? Int == 2)
    #expect(PackStore.pending(state, place: "home").first?["name"] as? String == "사원증")
    #expect(try PackStore.transition("home", entering: false).count == 1)
    #expect(try PackStore.transition("home", entering: false).isEmpty)
    _ = try PackStore.transition("home", entering: true)
    try PackStore.complete("badge")
    #expect(try PackStore.transition("home", entering: false).isEmpty)
    #expect(try PackStore.transition("cafe", entering: false).count == 1)
    let stale = String(data: try JSONSerialization.data(withJSONObject: fixture), encoding: .utf8)!
    #expect(try PackStore.save(expected: 1, json: stale) == false)
  }
}
