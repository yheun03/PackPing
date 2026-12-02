import SwiftUI
import WidgetKit
import AppIntents
import UserNotifications

struct PackingPreview: Identifiable {
  let id: String
  let name: String
  let place: String
  var action: Bool = false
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
        return PackingPreview(id: id, name: name, place: place, action: item["kind"] as? String == "action")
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
  static var title: LocalizedStringResource = "항목 하나 완료"
  @Parameter(title: "항목 ID") var itemID: String
  init() {}
  init(itemID: String) { self.itemID = itemID }
  func perform() async throws -> some IntentResult {
    try PackStore.complete(itemID)
    UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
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
    case .systemLarge: return 6
    case .systemMedium: return 4
    case .accessoryRectangular: return 3
    default: return 2
    }
  }
  private var remaining: Int { max(0, entry.items.count - limit) }
  private let ink = Color(red: 0.125, green: 0.133, blue: 0.122)
  var body: some View {
    Group {
      if lockScreen {
        if !entry.items.isEmpty {
          VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
              Text("확인할 \(entry.items.count)개")
              Spacer(minLength: 0)
              if remaining > 0 { Text("+\(remaining)개 더") }
            }
            .font(.system(size: 10, weight: .semibold))
            .lineLimit(1)
            ForEach(Array(entry.items.prefix(limit))) { item in
              Button(intent: CompletePackingItem(itemID: item.id)) {
                HStack(spacing: 4) {
                  Image(systemName: item.action ? "circle.dotted" : "circle")
                    .font(.system(size: 11))
                  Text(item.name)
                    .font(.system(size: 12, weight: .semibold))
                    .layoutPriority(1)
                  Spacer(minLength: 0)
                  Text(item.place)
                    .font(.system(size: 10))
                    .frame(maxWidth: 48, alignment: .trailing)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
              }
              .buttonStyle(.plain)
              .accessibilityLabel("\(item.place), \(item.action ? "할 일" : "챙길 물건"), \(item.name), 누르면 완료")
            }
          }
          .foregroundStyle(.primary)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else { Text(emptyTitle).font(.caption).lineLimit(2) }
      } else {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 6 : 10) {
          HStack(alignment: .firstTextBaseline) {
            Text("PackPing ↗").font(.system(size: family == .systemSmall ? 14 : 18, weight: .heavy, design: .rounded))
            Spacer(minLength: 2)
            Text("\(entry.items.count)개 남음").font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
          }
          if entry.items.isEmpty {
            Spacer(minLength: 0)
            Text(emptyTitle).font(.headline).lineLimit(3)
          } else if family == .systemMedium {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 8) {
              ForEach(Array(entry.items.prefix(limit))) { item in row(item) }
            }
          } else {
            ForEach(Array(entry.items.prefix(limit))) { item in row(item) }
          }
          Spacer(minLength: 0)
          Text(remaining > 0 ? "+\(remaining)개 더 보기 ↗" : "전체 목록 열기 ↗")
            .font(.system(size: 10, weight: .medium)).foregroundStyle(Color(red: 0.38, green: 0, blue: 1))
        }.foregroundStyle(ink)
      }
    }
    .containerBackground(for: .widget) {
      if lockScreen { Color.clear }
      else { Color(red: 0.973, green: 0.961, blue: 0.933) }
    }
    .widgetURL(URL(string: "packping://checklist"))
  }
  private var emptyTitle: String {
    entry.error ? "앱에서 저장소를 확인해주세요" : entry.hasItems ? "준비 끝.\n가볍게 출발!" : "물건도, 할 일도.\n여기에 적어봐요."
  }
  private func row(_ item: PackingPreview) -> some View {
    Button(intent: CompletePackingItem(itemID: item.id)) {
      HStack(alignment: .center, spacing: 8) {
        Image(systemName: item.action ? "circle.dotted" : "circle")
          .font(.system(size: family == .systemSmall ? 16 : 20)).foregroundStyle(Color(red: 0.38, green: 0, blue: 1))
        VStack(alignment: .leading, spacing: 2) {
          Text("\(item.place)에서 \(item.action ? "할 일" : "챙기기")")
            .font(.system(size: family == .systemSmall ? 10 : 11, weight: .medium)).foregroundStyle(.secondary).lineLimit(1)
          Text(item.name).font(.system(size: family == .systemSmall ? 14 : 16, weight: .bold)).lineLimit(1)
        }
        Spacer(minLength: 0)
      }
      .padding(.horizontal, family == .systemSmall ? 0 : 8)
      .padding(.vertical, family == .systemLarge ? 7 : 1)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(family == .systemLarge ? Color.white.opacity(0.8) : Color.clear, in: RoundedRectangle(cornerRadius: 14))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel("\(item.place)에서 \(item.name), 누르면 완료")
  }
}
@main
struct PackPingWidget: Widget {
  let kind = "PackPingWidget"
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: PackingProvider()) { PackingView(entry: $0) }
      .configurationDisplayName("PackPing 물건과 할 일")
      .description("어디서 무엇을 챙기고 할지 확인해요. 잠금화면 3개, 소형 2개, 중형 4개, 대형 6개. 누른 항목만 완료해요.")
      .supportedFamilies([.accessoryRectangular, .systemSmall, .systemMedium, .systemLarge])
  }
}
