import WidgetKit
import SwiftUI

// MARK: - Widget Design Tokens — Dark Enterprise Olive
private enum WDS {
    static let bg         = Color(red: 14/255,  green: 15/255,  blue: 8/255)   // #0E0F08
    static let accent     = Color(red: 128/255, green: 133/255, blue: 51/255) // #808533
    static let accentDim  = Color(red: 128/255, green: 133/255, blue: 51/255).opacity(0.12)
    static let accentText = Color(red: 240/255, green: 242/255, blue: 216/255) // cream #F0F2D8
    static let textPrimary   = Color(red: 240/255, green: 242/255, blue: 216/255)
    static let textSecondary = Color(red: 184/255, green: 186/255, blue: 160/255) // #B8BAA0
    static let textTertiary  = Color(red: 107/255, green: 109/255, blue: 90/255)    // #6B6D5A
}

private let widgetPlan: [(name: String, icon: String, isRest: Bool)] = [
    ("Legs", "figure.strengthtraining.traditional", false),
    ("Push", "arrow.up.circle", false),
    ("Pull", "arrow.down.circle", false),
    ("Upper", "figure.arms.open", false),
    ("Shoulders & Core", "figure.core.training", false),
    ("Rest", "bed.double", true),
    ("Full Rest", "moon.zzz", true),
]

// MARK: - Timeline

struct FitEntry: TimelineEntry {
    let date: Date
    let dayName: String
    let icon: String
    let isRest: Bool
    let dayNumber: Int
}

struct FitProvider: TimelineProvider {
    nonisolated func placeholder(in context: Context) -> FitEntry {
        FitEntry(date: Date(), dayName: "Push", icon: "arrow.up.circle", isRest: false, dayNumber: 2)
    }

    nonisolated func getSnapshot(in context: Context, completion: @escaping (FitEntry) -> Void) {
        completion(todayEntry())
    }

    nonisolated func getTimeline(in context: Context, completion: @escaping (Timeline<FitEntry>) -> Void) {
        let midnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: Date())!)
        completion(Timeline(entries: [todayEntry()], policy: .after(midnight)))
    }

    nonisolated private func todayEntry() -> FitEntry {
        let idx = (Calendar.current.component(.weekday, from: Date()) + 5) % 7
        let plan = widgetPlan[idx]
        return FitEntry(date: Date(), dayName: plan.name, icon: plan.icon, isRest: plan.isRest, dayNumber: idx + 1)
    }
}

// MARK: - Small Widget

struct SmallWidgetView: View {
    let entry: FitEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("MFB")
                .font(.custom("Georgia", size: 11).weight(.bold))
                .tracking(3)
                .foregroundColor(WDS.accent)

            Spacer()

            Image(systemName: entry.icon)
                .font(.system(size: 24))
                .foregroundColor(WDS.accent)
                .padding(.bottom, 2)

            Text(entry.dayName)
                .font(.custom("Georgia", size: 15).weight(.bold))
                .foregroundColor(WDS.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(entry.isRest ? "Recovery Day" : "Day \(entry.dayNumber)")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(WDS.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Medium Widget

struct MediumWidgetView: View {
    let entry: FitEntry

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text("MFB")
                    .font(.custom("Georgia", size: 11).weight(.bold))
                    .tracking(3)
                    .foregroundColor(WDS.accent)

                Spacer()

                Text(entry.isRest ? "RECOVERY" : "TODAY'S SESSION")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(2)
                    .foregroundColor(WDS.textTertiary)

                Text(entry.dayName)
                    .font(.custom("Georgia", size: 20))
                    .foregroundColor(WDS.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("Day \(entry.dayNumber) of 7")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(WDS.textSecondary)
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(WDS.accentDim)
                    .frame(width: 64, height: 64)
                Image(systemName: entry.icon)
                    .font(.system(size: 28))
                    .foregroundColor(WDS.accent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Entry View

struct MyFitnessBuddyWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: FitEntry

    var body: some View {
        switch family {
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget

@main
struct MyFitnessBuddyWidget: Widget {
    let kind = "MyFitnessBuddyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FitProvider()) { entry in
            MyFitnessBuddyWidgetEntryView(entry: entry)
                .containerBackground(WDS.bg, for: .widget)
        }
        .configurationDisplayName("MyFitnessBuddy")
        .description("Today's workout plan at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
