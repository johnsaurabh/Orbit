import WidgetKit
import SwiftUI

struct OrbitWidgetEntry: TimelineEntry {
    let date: Date
    let pendingReviews: Int
    let streak: Int
}

struct OrbitWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> OrbitWidgetEntry {
        OrbitWidgetEntry(date: Date(), pendingReviews: 6, streak: 19)
    }

    func getSnapshot(in context: Context, completion: @escaping (OrbitWidgetEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<OrbitWidgetEntry>) -> Void) {
        let entry = OrbitWidgetEntry(date: Date(), pendingReviews: 6, streak: 19)
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(900))))
    }
}

struct OrbitWidgetView: View {
    var entry: OrbitWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Orbit")
                .font(.headline)
            HStack {
                VStack(alignment: .leading) {
                    Text("\(entry.pendingReviews)")
                        .font(.title.bold())
                    Text("reviews")
                        .font(.caption)
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("\(entry.streak)")
                        .font(.title.bold())
                    Text("day streak")
                        .font(.caption)
                }
            }
        }
        .containerBackground(.black, for: .widget)
        .foregroundStyle(.white)
    }
}

@main
struct OrbitWidget: Widget {
    let kind = "OrbitWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: OrbitWidgetProvider()) { entry in
            OrbitWidgetView(entry: entry)
        }
        .configurationDisplayName("Orbit Snapshot")
        .description("Pending reviews and contribution streak.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

