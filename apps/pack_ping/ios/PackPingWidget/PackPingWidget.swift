import SwiftUI
import WidgetKit
import AppIntents
import UserNotifications

struct PackingPreview: Identifiable {
  let id: String
  let name: String
  let place: String
}
struct PackingEntry: TimelineEntry {
  let date: Date
  let items: [PackingPreview]
  let hasItems: Bool
  let error: Bool
}
struct PackingProvider: TimelineProvider {
  func placeholder(in context: Context) -> PackingEntry {
    PackingEntry(date: Date(), items: [
      PackingPreview(id: "sample-1", name: "사원증", place: "집"),
      PackingPreview(id: "sample-2", name: "충전기", place: "카페"),
      PackingPreview(id: "sample-3", name: "에어팟", place: "집")
    ], hasItems: true, error: false)
  }
  func current() -> PackingEntry {
    do {
      let state = try PackStore.read()
      var places: [String: String] = [:]
      for p in state["places"] as? [[String: Any]] ?? [] {
        if let id = p["id"] as? String, let name = p["name"] as? String { places[id] = name }
      }
      let items = PackStore.pending(state).compactMap { item -> PackingPreview? in
        guard let id = item["id"] as? String, let name = item["name"] as? String else { return nil }
        let place = (item["placeId"] as? String).flatMap { places[$0] } ?? "장소 없음"
        return PackingPreview(id: id, name: name, place: place)
      }
      return PackingEntry(date: Date(), items: items,
        hasItems: !(state["items"] as? [[String: Any]] ?? []).isEmpty, error: false)
    } catch { return PackingEntry(date: Date(), items: [], hasItems: false, error: true) }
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
    try PackStore.complete(itemID)
    UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    WidgetCenter.shared.reloadAllTimelines()
    return .result()
  }
}
struct PackingView: View {
  let entry: PackingEntry
  @Environment(\.widgetFamily) private var family
  private var lockScreen: Bool { family == .accessoryRectangular }
  private var limit: Int {
    switch family {
    case .systemLarge: return 8
    case .systemMedium: return 4
    case .accessoryRectangular: return 2
    default: return 3
    }
  }
  private var remaining: Int { max(0, entry.items.count - limit) }
  var body: some View {
    Group {
      if lockScreen {
        VStack(alignment: .leading, spacing: 2) {
          Text("\(entry.items.count)개 남음\(remaining > 0 ? " / +\(remaining)개는 앱에서" : "")").font(.caption2)
          if entry.items.isEmpty { Text(emptyTitle).font(.caption).lineLimit(2) }
          ForEach(Array(entry.items.prefix(limit))) { item in row(item, compact: true) }
        }
      } else {
        VStack(alignment: .leading, spacing: family == .systemLarge ? 10 : 5) {
          HStack {
            Text("PackPing ↗").font(.system(size: 15, weight: .heavy, design: .rounded))
            Spacer(minLength: 2)
            if family != .systemSmall { Text("\(entry.items.count)개 남음").font(.caption).bold() }
          }
          if family == .systemSmall { Text("\(entry.items.count)개 챙길 시간").font(.caption2) }
          if entry.items.isEmpty {
            Spacer(minLength: 0)
            Text(emptyTitle).font(.headline).lineLimit(3)
            Spacer(minLength: 0)
          } else {
            ForEach(Array(entry.items.prefix(limit))) { item in row(item, compact: false) }
            Spacer(minLength: 0)
          }
          Text(remaining > 0 ? "+\(remaining)개 더 보기 ↗" : "전체 목록 열기 ↗")
            .font(.caption2).foregroundStyle(lockScreen ? Color.primary : Color(red: 0.38, green: 0, blue: 1))
        }
      }
    }
    .containerBackground(for: .widget) {
      if lockScreen { Color.clear }
      else { Color(red: 0.995, green: 0.918, blue: 0.467) }
    }
    .widgetURL(URL(string: "packping://checklist"))
  }
  private var emptyTitle: String {
    entry.error ? "앱에서 저장소를 확인해주세요" : entry.hasItems ? "다 챙겼다.\n가볍게 출발!" : "첫 물건을 적어봐요."
  }
  private func row(_ item: PackingPreview, compact: Bool) -> some View {
    Button(intent: CompletePackingItem(itemID: item.id)) {
      HStack(spacing: 6) {
        Image(systemName: "circle").font(compact ? .caption2 : .body)
        Text(item.name).font(compact ? .caption2 : .system(size: family == .systemLarge ? 16 : 13, weight: .semibold)).lineLimit(1)
        Spacer(minLength: 0)
        if !compact && family != .systemSmall { Text(item.place).font(.caption2).lineLimit(1).foregroundStyle(.secondary) }
      }
      .padding(.vertical, compact ? 0 : 3)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel("\(item.name), \(item.place), 챙겼어요")
  }
}
@main
struct PackPingWidget: Widget {
  let kind = "PackPingWidget"
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: PackingProvider()) { PackingView(entry: $0) }
      .configurationDisplayName("PackPing 챙길 목록")
      .description("챙길 물건을 여러 개 보고, 누른 물건 하나만 완료해요. 큰 위젯에서 더 많이 볼 수 있어요.")
      .supportedFamilies([.accessoryRectangular, .systemSmall, .systemMedium, .systemLarge])
  }
}
