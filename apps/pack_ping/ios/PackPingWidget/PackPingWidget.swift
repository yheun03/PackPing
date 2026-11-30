import SwiftUI
import WidgetKit
import AppIntents
import UserNotifications

struct PackingEntry: TimelineEntry {
  let date: Date
  let itemID: String?
  let name: String
  let count: Int
}
struct PackingProvider: TimelineProvider {
  func placeholder(in context: Context) -> PackingEntry {
    PackingEntry(date: Date(), itemID: nil, name: "사원증", count: 2)
  }
  func current() -> PackingEntry {
    do {
      let remaining = PackStore.pending(try PackStore.read())
      return PackingEntry(date: Date(), itemID: remaining.first?["id"] as? String,
        name: remaining.first?["name"] as? String ?? "모두 챙겼어요!", count: remaining.count)
    } catch { return PackingEntry(date: Date(), itemID: nil, name: "앱을 열어 저장소를 확인하세요", count: 0) }
  }
  func getSnapshot(in context: Context, completion: @escaping (PackingEntry) -> Void) { completion(current()) }
  func getTimeline(in context: Context, completion: @escaping (Timeline<PackingEntry>) -> Void) {
    completion(Timeline(entries: [current()], policy: .never))
  }
}
struct CompletePackingItem: AppIntent {
  static var title: LocalizedStringResource = "물건 하나 완료"
  @Parameter(title: "물건 ID") var itemID: String
  init() {}
  init(itemID: String) { self.itemID = itemID }
  func perform() async throws -> some IntentResult {
    // The ID comes from the displayed entry, never from the next pending item.
    try PackStore.complete(itemID)
    UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    WidgetCenter.shared.reloadAllTimelines()
    return .result()
  }
}
struct PackingView: View {
  let entry: PackingEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(entry.name).font(.headline).lineLimit(1)
      HStack {
        Text("\(entry.count)개 남음").font(.caption)
        if let id = entry.itemID {
          Button(intent: CompletePackingItem(itemID: id)) { Text("챙겼어요").font(.caption) }
            .buttonStyle(.plain)
        }
      }
    }
    .containerBackground(.fill.tertiary, for: .widget)
  }
}
@main
struct PackPingWidget: Widget {
  let kind = "PackPingWidget"
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: PackingProvider()) { PackingView(entry: $0) }
      .configurationDisplayName("PackPing")
      .description("대표 물건과 남은 개수를 확인하고 한 개씩 챙겨요.")
      .supportedFamilies([.accessoryRectangular, .systemSmall])
  }
}
