import WidgetKit
import SwiftUI

struct Day: TimelineEntry { let date: Date }

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Day { Day(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (Day) -> Void) { completion(Day(date: .now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Day>) -> Void) {
        let cal = Calendar.current, today = cal.startOfDay(for: .now)
        let entries = (0..<7).map { Day(date: cal.date(byAdding: .day, value: $0, to: today)!) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct DayView: View {
    @Environment(\.widgetFamily) var family
    let entry: Day
    var body: some View {
        Group {
            if family == .accessoryRectangular {
                VStack(alignment: .leading) {
                    Text(entry.date.text(.persian, "EEEE d MMMM")).bold()
                    Text(Occasions.on(entry.date).first?.title ?? entry.date.text(.gregorian))
                }
            } else {
                VStack {
                    Text(entry.date.text(.persian, "EEEE"))
                    Text(entry.date.text(.persian, "d")).font(.system(size: 52, weight: .bold)).foregroundStyle(accent)
                    Text(entry.date.text(.persian, "MMMM y"))
                    Text(entry.date.text(.gregorian)).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .containerBackground(.background, for: .widget)
    }
}

@main
struct TaghvimWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "today", provider: Provider()) { DayView(entry: $0) }
            .configurationDisplayName("تاریخ امروز")
            .supportedFamilies([.systemSmall, .accessoryRectangular])
    }
}
