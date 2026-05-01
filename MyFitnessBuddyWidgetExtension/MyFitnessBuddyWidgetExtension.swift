import WidgetKit
import SwiftUI

// MARK: - Design Tokens (mirrored from DS in the main app)
private enum WDS {
    static let bg            = Color(red: 14/255,  green: 15/255,  blue: 8/255)    // #0E0F08
    static let surface       = Color(red: 22/255,  green: 23/255,  blue: 16/255)   // #161710
    static let surfaceHigh   = Color(red: 30/255,  green: 32/255,  blue: 22/255)   // #1E2016
    static let accent        = Color(red: 128/255, green: 133/255, blue: 51/255)   // #808533
    static let accentDim     = Color(red: 128/255, green: 133/255, blue: 51/255).opacity(0.12)
    static let accentText    = Color(red: 240/255, green: 242/255, blue: 216/255)  // #F0F2D8
    static let textPrimary   = Color(red: 240/255, green: 242/255, blue: 216/255)
    static let textSecondary = Color(red: 184/255, green: 186/255, blue: 160/255)  // #B8BAA0
    static let textTertiary  = Color(red: 107/255, green: 109/255, blue: 90/255)   // #6B6D5A
    static let border        = Color(red: 128/255, green: 133/255, blue: 51/255).opacity(0.15)
}

// MARK: - Data Model

enum WidgetMetric: Int, CaseIterable {
    case steps = 0
    case water = 1
    case workout = 2
}

struct FitnessEntry: TimelineEntry {
    let date: Date
    let metric: WidgetMetric
    let steps: Int
    let stepGoal: Int
    let waterGlasses: Int
    let waterGoal: Int
    let todayPlan: String
    let tomorrowPlan: String
    let todayWorkoutLogged: Bool
    let todayPlanIcon: String
    let tomorrowPlanIcon: String
    let restTimerEnd: Date?
}

func compactSteps(_ n: Int) -> String {
    if n < 1000 { return "\(n)" }
    let k = Double(n) / 1000.0
    if k < 10 {
        let tenths = Int(k * 10) % 10
        return tenths == 0 ? "\(Int(k))k" : "\(Int(k)).\(tenths)k"
    }
    return "\(Int(k))k"
}

// MARK: - Timeline Provider

struct FitnessTimelineProvider: TimelineProvider {
    private let sharedDefaults = UserDefaults(suiteName: "group.com.sush.MyFitnessBuddy")

    func placeholder(in context: Context) -> FitnessEntry {
        FitnessEntry(
            date: .now, metric: .steps, steps: 6500, stepGoal: 10000,
            waterGlasses: 4, waterGoal: 8,
            todayPlan: "Push", tomorrowPlan: "Pull",
            todayWorkoutLogged: false, todayPlanIcon: "arrow.up.circle", tomorrowPlanIcon: "arrow.down.circle",
            restTimerEnd: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (FitnessEntry) -> Void) {
        completion(makeEntry(for: .steps, date: .now, timerEnd: nil))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FitnessEntry>) -> Void) {
        let now = Date()
        var entries: [FitnessEntry] = []
        let metrics = WidgetMetric.allCases

        let timerEndRaw = sharedDefaults?.double(forKey: "restTimerEnd") ?? 0
        let timerEnd: Date? = timerEndRaw > 0 ? Date(timeIntervalSince1970: timerEndRaw) : nil
        let timerActive = timerEnd != nil && timerEnd! > now

        for cycle in 0..<5 {
            for (index, metric) in metrics.enumerated() {
                let minuteOffset = cycle * 3 + index
                let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: now)!
                entries.append(makeEntry(for: metric, date: entryDate, timerEnd: timerActive ? timerEnd : nil))
            }
        }

        var refreshDate = Calendar.current.date(byAdding: .minute, value: 15, to: now)!
        if let end = timerEnd, timerActive {
            refreshDate = min(refreshDate, end.addingTimeInterval(1))
        }
        completion(Timeline(entries: entries, policy: .after(refreshDate)))
    }

    private func makeEntry(for metric: WidgetMetric, date: Date, timerEnd: Date?) -> FitnessEntry {
        let today = isoDate(from: Date())
        let dataDate = sharedDefaults?.string(forKey: "dataDate") ?? ""
        let isToday = dataDate == today

        let stepGoalRaw = sharedDefaults?.integer(forKey: "stepGoal") ?? 0
        let waterGoalRaw = sharedDefaults?.integer(forKey: "waterGoal") ?? 0

        return FitnessEntry(
            date: date,
            metric: metric,
            steps: isToday ? (sharedDefaults?.integer(forKey: "todaySteps") ?? 0) : 0,
            stepGoal: stepGoalRaw > 0 ? stepGoalRaw : 10000,
            waterGlasses: isToday ? (sharedDefaults?.integer(forKey: "waterGlasses") ?? 0) : 0,
            waterGoal: waterGoalRaw > 0 ? waterGoalRaw : 8,
            todayPlan: sharedDefaults?.string(forKey: "todayPlanName") ?? "Rest",
            tomorrowPlan: sharedDefaults?.string(forKey: "tomorrowPlanName") ?? "Rest",
            todayWorkoutLogged: isToday ? (sharedDefaults?.bool(forKey: "todayWorkoutLogged") ?? false) : false,
            todayPlanIcon: sharedDefaults?.string(forKey: "todayPlanIcon") ?? "figure.strengthtraining.traditional",
            tomorrowPlanIcon: sharedDefaults?.string(forKey: "tomorrowPlanIcon") ?? "figure.strengthtraining.traditional",
            restTimerEnd: timerEnd
        )
    }

    private func isoDate(from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

// MARK: - Widget Definition

struct FitnessLockScreenWidget: Widget {
    let kind: String = "FitnessLockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FitnessTimelineProvider()) { entry in
            FitnessWidgetEntryView(entry: entry)
                .containerBackground(WDS.bg, for: .widget)
        }
        .configurationDisplayName("Fitness Buddy")
        .description("Track your streak, steps, and hydration at a glance.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .systemSmall, .systemMedium])
    }
}

// MARK: - Entry View Router

struct FitnessWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: FitnessEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            rectangularView
        }
    }

    var timerActive: Bool {
        if let end = entry.restTimerEnd, end > entry.date { return true }
        return false
    }

    @ViewBuilder
    var circularView: some View {
        if timerActive {
            RestTimerCircularView(end: entry.restTimerEnd!)
        } else {
            switch entry.metric {
            case .steps:
                StepsCircularView(entry: entry)
            case .water:
                HydrationCircularView(entry: entry)
            case .workout:
                WorkoutCircularView(entry: entry)
            }
        }
    }

    @ViewBuilder
    var rectangularView: some View {
        if timerActive {
            RestTimerRectangularView(end: entry.restTimerEnd!)
        } else {
            switch entry.metric {
            case .steps:
                StepsRectangularView(entry: entry)
            case .water:
                HydrationRectangularView(entry: entry)
            case .workout:
                WorkoutRectangularView(entry: entry)
            }
        }
    }
}

// MARK: - Home Screen Small Widget

struct SmallWidgetView: View {
    let entry: FitnessEntry
    var stepProgress: Double { min(1.0, Double(entry.steps) / Double(max(1, entry.stepGoal))) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Brand mark
            Text("MFB")
                .font(.custom("Georgia", size: 10).weight(.bold))
                .tracking(3)
                .foregroundStyle(WDS.accent)

            Spacer()

            // Today's plan
            HStack(spacing: 5) {
                Image(systemName: entry.todayWorkoutLogged ? entry.tomorrowPlanIcon : entry.todayPlanIcon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(WDS.accent)
                Text(entry.todayWorkoutLogged ? entry.tomorrowPlan : entry.todayPlan)
                    .font(.custom("Georgia", size: 12))
                    .foregroundStyle(WDS.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            // Steps
            HStack(spacing: 4) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 10))
                    .foregroundStyle(WDS.accent)
                Text(compactSteps(entry.steps))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(WDS.textPrimary)
            }
            Text("steps")
                .font(.system(size: 10))
                .foregroundStyle(WDS.textTertiary)

            // Water dots
            HStack(spacing: 3) {
                ForEach(0..<entry.waterGoal, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(i < entry.waterGlasses ? WDS.accent : WDS.border)
                        .frame(width: 6, height: 10)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Home Screen Medium Widget

struct MediumWidgetView: View {
    let entry: FitnessEntry
    var stepProgress: Double { min(1.0, Double(entry.steps) / Double(max(1, entry.stepGoal))) }
    var waterProgress: Double { min(1.0, Double(entry.waterGlasses) / Double(max(1, entry.waterGoal))) }

    var body: some View {
        HStack(spacing: 16) {
            // Session block
            VStack(alignment: .leading, spacing: 4) {
                Text("MFB")
                    .font(.custom("Georgia", size: 10).weight(.bold))
                    .tracking(3)
                    .foregroundStyle(WDS.accent)
                Spacer()
                Text(entry.todayWorkoutLogged ? "TOMORROW" : "TODAY")
                    .font(.system(size: 8, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(WDS.textTertiary)
                HStack(spacing: 5) {
                    Image(systemName: entry.todayWorkoutLogged ? entry.tomorrowPlanIcon : entry.todayPlanIcon)
                        .font(.system(size: 13))
                        .foregroundStyle(WDS.accent)
                    Text(entry.todayWorkoutLogged ? entry.tomorrowPlan : entry.todayPlan)
                        .font(.custom("Georgia", size: 15))
                        .foregroundStyle(WDS.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Divider
            Rectangle()
                .fill(WDS.border)
                .frame(width: 1)
                .padding(.vertical, 4)

            // Steps block
            VStack(alignment: .leading, spacing: 4) {
                Text("STEPS")
                    .font(.system(size: 8, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(WDS.textTertiary)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(compactSteps(entry.steps))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(WDS.textPrimary)
                    Text("/ \(compactSteps(entry.stepGoal))")
                        .font(.system(size: 10))
                        .foregroundStyle(WDS.textTertiary)
                }
                ProgressView(value: stepProgress)
                    .tint(WDS.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Water block
            VStack(alignment: .leading, spacing: 4) {
                Text("WATER")
                    .font(.system(size: 8, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(WDS.textTertiary)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(entry.waterGlasses)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(WDS.textPrimary)
                    Text("/ \(entry.waterGoal)")
                        .font(.system(size: 10))
                        .foregroundStyle(WDS.textTertiary)
                }
                ProgressView(value: waterProgress)
                    .tint(WDS.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Circular Views

struct StepsCircularView: View {
    let entry: FitnessEntry
    var progress: Double { min(1.0, Double(entry.steps) / Double(max(1, entry.stepGoal))) }
    var body: some View {
        Gauge(value: progress) {
            Image(systemName: "figure.walk")
        } currentValueLabel: {
            Text(compactSteps(entry.steps))
                .font(.system(size: 12, weight: .bold))
        }
        .gaugeStyle(.accessoryCircular)
    }
}

struct HydrationCircularView: View {
    let entry: FitnessEntry
    var progress: Double { min(1.0, Double(entry.waterGlasses) / Double(max(1, entry.waterGoal))) }
    var body: some View {
        Gauge(value: progress) {
            Image(systemName: "drop.fill")
        } currentValueLabel: {
            Text("\(entry.waterGlasses)/\(entry.waterGoal)")
                .font(.system(size: 10, weight: .bold))
        }
        .gaugeStyle(.accessoryCircular)
    }
}

struct WorkoutCircularView: View {
    let entry: FitnessEntry
    var displayName: String { entry.todayWorkoutLogged ? entry.tomorrowPlan : entry.todayPlan }
    var displayIcon: String { entry.todayWorkoutLogged ? entry.tomorrowPlanIcon : entry.todayPlanIcon }
    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 1) {
                Image(systemName: displayIcon)
                    .font(.system(size: 10))
                Text(displayName)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - Rectangular Views

struct StepsRectangularView: View {
    let entry: FitnessEntry
    var progress: Double { min(1.0, Double(entry.steps) / Double(max(1, entry.stepGoal))) }
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "figure.walk")
                Text("\(compactSteps(entry.steps)) steps")
                    .font(.system(size: 13, weight: .bold))
            }
            ProgressView(value: progress)
            Text("\(Int(progress * 100))% of \(compactSteps(entry.stepGoal)) goal")
                .font(.system(size: 11))
                .opacity(0.7)
        }
    }
}

struct HydrationRectangularView: View {
    let entry: FitnessEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "drop.fill")
                Text("Hydration")
                    .font(.system(size: 13, weight: .bold))
            }
            HStack(spacing: 3) {
                ForEach(0..<entry.waterGoal, id: \.self) { i in
                    Image(systemName: i < entry.waterGlasses ? "drop.fill" : "drop")
                        .font(.system(size: 10))
                        .opacity(i < entry.waterGlasses ? 1.0 : 0.3)
                }
            }
            Text("\(entry.waterGlasses)/\(entry.waterGoal) glasses")
                .font(.system(size: 11))
                .opacity(0.7)
        }
    }
}

struct WorkoutRectangularView: View {
    let entry: FitnessEntry
    var body: some View {
        HStack(spacing: 8) {
            if entry.todayWorkoutLogged {
                Image(systemName: entry.tomorrowPlanIcon)
                    .font(.system(size: 18))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tomorrow")
                        .font(.system(size: 11))
                        .opacity(0.7)
                    Text(entry.tomorrowPlan)
                        .font(.system(size: 14, weight: .bold))
                }
            } else {
                Image(systemName: entry.todayPlanIcon)
                    .font(.system(size: 18))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today")
                        .font(.system(size: 11))
                        .opacity(0.7)
                    Text(entry.todayPlan)
                        .font(.system(size: 14, weight: .bold))
                }
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Rest Timer Widget Views

struct RestTimerCircularView: View {
    let end: Date
    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 1) {
                Image(systemName: "timer")
                    .font(.system(size: 10))
                Text(end, style: .timer)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .multilineTextAlignment(.center)
            }
        }
    }
}

struct RestTimerRectangularView: View {
    let end: Date
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
                .font(.system(size: 20))
            VStack(alignment: .leading, spacing: 2) {
                Text("Rest Timer")
                    .font(.system(size: 11))
                    .opacity(0.7)
                Text(end, style: .timer)
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Previews

#Preview(as: .accessoryCircular) {
    FitnessLockScreenWidget()
} timeline: {
    FitnessEntry(date: .now, metric: .steps, steps: 6500, stepGoal: 10000, waterGlasses: 5, waterGoal: 8, todayPlan: "Push", tomorrowPlan: "Pull", todayWorkoutLogged: false, todayPlanIcon: "arrow.up.circle", tomorrowPlanIcon: "arrow.down.circle", restTimerEnd: nil)
    FitnessEntry(date: .now, metric: .water, steps: 6500, stepGoal: 10000, waterGlasses: 5, waterGoal: 8, todayPlan: "Push", tomorrowPlan: "Pull", todayWorkoutLogged: false, todayPlanIcon: "arrow.up.circle", tomorrowPlanIcon: "arrow.down.circle", restTimerEnd: nil)
    FitnessEntry(date: .now, metric: .workout, steps: 6500, stepGoal: 10000, waterGlasses: 5, waterGoal: 8, todayPlan: "Push", tomorrowPlan: "Pull", todayWorkoutLogged: true, todayPlanIcon: "arrow.up.circle", tomorrowPlanIcon: "arrow.down.circle", restTimerEnd: nil)
}
