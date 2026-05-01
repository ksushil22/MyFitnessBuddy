import SwiftUI
import AVFoundation
import AudioToolbox
import UserNotifications
import Combine
import WidgetKit

// MARK: - Design System — Dark Enterprise Olive
// Near-black backgrounds; olive only on accent & subtle borders.
struct DS {
    // Backgrounds & surfaces (neutral-dark, barely warm)
    static let bg          = Color(hex: "0E0F08")
    static let surface     = Color(hex: "161710")
    static let surfaceHigh = Color(hex: "1E2016")
    // Borders / dividers — olive tint at low opacity
    static let border     = Color(hex: "808533").opacity(0.15)
    static let borderHigh = Color(hex: "808533").opacity(0.30)
    // Text (cream primary; muted warm grays for hierarchy)
    static let textPrimary   = Color(hex: "F0F2D8")
    static let textSecondary = Color(hex: "B8BAA0")
    static let textTertiary  = Color(hex: "6B6D5A")
    // Accent — restrained olive
    static let accent    = Color(hex: "808533")
    static let accentDim = Color(hex: "808533").opacity(0.12)
    static let accentText = Color(hex: "F0F2D8")
    // Semantic states (kept as-is per spec)
    static let danger = Color(hex: "FF5C5C")
    static let warn   = Color(hex: "FFAA33")
    static let blue   = Color(hex: "4A90E2")

    struct Font {
        static let display = SwiftUI.Font.custom("Georgia", size: 26).weight(.bold)
        static let title = SwiftUI.Font.custom("Georgia", size: 20)
        static let headline = SwiftUI.Font.system(size: 15, weight: .semibold)
        static let body = SwiftUI.Font.system(size: 14)
        static let caption = SwiftUI.Font.system(size: 11, weight: .medium)
        static let micro = SwiftUI.Font.system(size: 10, weight: .semibold)
        static let mono = SwiftUI.Font.system(size: 13, weight: .medium, design: .monospaced)
    }
    static let radius: CGFloat = 14
    static let radiusSm: CGFloat = 8
}

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var i: UInt64 = 0; Scanner(string: h).scanHexInt64(&i)
        self.init(red: Double((i>>16)&0xFF)/255, green: Double((i>>8)&0xFF)/255, blue: Double(i&0xFF)/255)
    }
}

extension Date {
    var shortDate: String { let f = DateFormatter(); f.dateFormat = "MMM d"; return f.string(from: self) }
    var isoDate: String { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: self) }
}

// MARK: - FOOD DATABASE (Indian + common foods, no API needed)
struct FoodItem: Identifiable, Codable {
    var id = UUID()
    let name: String
    let calories: Int   // per typical serving
    let protein: Int
    let serving: String
    let category: String
}

let foodDB: [FoodItem] = [
    // Dal & Legumes
    FoodItem(name:"Moong Dal (1 bowl)",calories:150,protein:11,serving:"1 bowl",category:"Dal"),
    FoodItem(name:"Masoor Dal (1 bowl)",calories:165,protein:13,serving:"1 bowl",category:"Dal"),
    FoodItem(name:"Chana Dal (1 bowl)",calories:190,protein:14,serving:"1 bowl",category:"Dal"),
    FoodItem(name:"Rajma (1 bowl)",calories:210,protein:15,serving:"1 bowl",category:"Dal"),
    FoodItem(name:"Toor Dal (1 bowl)",calories:155,protein:11,serving:"1 bowl",category:"Dal"),
    FoodItem(name:"Chole (1 bowl)",calories:200,protein:12,serving:"1 bowl",category:"Dal"),
    // Breads
    FoodItem(name:"Wheat Roti (1 piece)",calories:100,protein:3,serving:"1 piece",category:"Bread"),
    FoodItem(name:"Jowar Roti (1 piece)",calories:95,protein:3,serving:"1 piece",category:"Bread"),
    FoodItem(name:"Multigrain Roti (1 piece)",calories:90,protein:4,serving:"1 piece",category:"Bread"),
    FoodItem(name:"Paratha (1 plain)",calories:200,protein:4,serving:"1 piece",category:"Bread"),
    FoodItem(name:"Puri (1 piece)",calories:130,protein:2,serving:"1 piece",category:"Bread"),
    // Rice
    FoodItem(name:"White Rice (1 cup cooked)",calories:200,protein:4,serving:"1 cup",category:"Rice"),
    FoodItem(name:"Brown Rice (1 cup cooked)",calories:190,protein:5,serving:"1 cup",category:"Rice"),
    FoodItem(name:"Khichdi (1 bowl)",calories:220,protein:9,serving:"1 bowl",category:"Rice"),
    // Eggs
    FoodItem(name:"Boiled Egg (whole)",calories:70,protein:6,serving:"1 egg",category:"Eggs"),
    FoodItem(name:"Egg White",calories:17,protein:4,serving:"1 white",category:"Eggs"),
    FoodItem(name:"Scrambled Eggs (2 eggs)",calories:160,protein:12,serving:"2 eggs",category:"Eggs"),
    FoodItem(name:"Omelette (2 eggs)",calories:180,protein:13,serving:"2 eggs",category:"Eggs"),
    // Chicken
    FoodItem(name:"Chicken Breast (150g grilled)",calories:248,protein:46,serving:"150g",category:"Chicken"),
    FoodItem(name:"Chicken Tandoori (150g)",calories:220,protein:40,serving:"150g",category:"Chicken"),
    FoodItem(name:"Chicken Curry (1 bowl)",calories:280,protein:28,serving:"1 bowl",category:"Chicken"),
    FoodItem(name:"Chicken Tikka (6 pieces)",calories:240,protein:36,serving:"6 pcs",category:"Chicken"),
    // Dairy
    FoodItem(name:"Paneer (100g)",calories:265,protein:18,serving:"100g",category:"Dairy"),
    FoodItem(name:"Low Fat Paneer (100g)",calories:190,protein:20,serving:"100g",category:"Dairy"),
    FoodItem(name:"Dahi / Curd (1 cup)",calories:100,protein:8,serving:"1 cup",category:"Dairy"),
    FoodItem(name:"Raita (1 bowl)",calories:80,protein:5,serving:"1 bowl",category:"Dairy"),
    FoodItem(name:"Haldi Milk (1 cup)",calories:130,protein:6,serving:"1 cup",category:"Dairy"),
    FoodItem(name:"Whey Protein (1 scoop)",calories:120,protein:24,serving:"1 scoop",category:"Dairy"),
    // Vegetables
    FoodItem(name:"Sabzi / Vegetable Curry (1 bowl)",calories:80,protein:3,serving:"1 bowl",category:"Vegetables"),
    FoodItem(name:"Palak Sabzi (1 bowl)",calories:70,protein:4,serving:"1 bowl",category:"Vegetables"),
    FoodItem(name:"Aloo Sabzi (1 bowl)",calories:130,protein:3,serving:"1 bowl",category:"Vegetables"),
    FoodItem(name:"Mixed Salad (1 bowl)",calories:35,protein:2,serving:"1 bowl",category:"Vegetables"),
    FoodItem(name:"Boiled Sprouts (1 bowl)",calories:90,protein:8,serving:"1 bowl",category:"Vegetables"),
    // Snacks & Breakfast
    FoodItem(name:"Banana",calories:90,protein:1,serving:"1 medium",category:"Fruits"),
    FoodItem(name:"Apple",calories:80,protein:0,serving:"1 medium",category:"Fruits"),
    FoodItem(name:"Poha (1 plate)",calories:250,protein:5,serving:"1 plate",category:"Snacks"),
    FoodItem(name:"Upma (1 bowl)",calories:200,protein:5,serving:"1 bowl",category:"Snacks"),
    FoodItem(name:"Idli (2 pieces)",calories:130,protein:4,serving:"2 pieces",category:"Snacks"),
    FoodItem(name:"Dosa (1 plain)",calories:160,protein:4,serving:"1 dosa",category:"Snacks"),
    FoodItem(name:"Sambar (1 bowl)",calories:90,protein:5,serving:"1 bowl",category:"Dal"),
    FoodItem(name:"Peanuts (30g)",calories:170,protein:8,serving:"30g",category:"Snacks"),
    FoodItem(name:"Greek Yogurt (150g)",calories:100,protein:15,serving:"150g",category:"Dairy"),
    FoodItem(name:"Oats (1 bowl cooked)",calories:160,protein:6,serving:"1 bowl",category:"Breakfast"),
    FoodItem(name:"Chai with milk (1 cup)",calories:60,protein:2,serving:"1 cup",category:"Drinks"),
    FoodItem(name:"Black Coffee",calories:5,protein:0,serving:"1 cup",category:"Drinks"),
    FoodItem(name:"Coconut Water",calories:45,protein:2,serving:"1 glass",category:"Drinks"),
]

// MARK: - PLAN ENGINE (smart adaptive logic, no API)
struct PlanEngine {
    // Earliest date the user logged anything — best proxy for programme start
    static func programmeStartDate(store: FitStore) -> Date? {
        let dates: [Date] = store.workouts.map(\.date)
            + store.checkIns.map(\.date)
            + store.meals.map(\.date)
        return dates.min()
    }

    // Calendar weeks elapsed since first activity (0 = still in week 1)
    static func weeksElapsed(store: FitStore) -> Int {
        guard let start = programmeStartDate(store: store) else { return 0 }
        let days = Calendar.current.dateComponents([.day], from: start, to: Date()).day ?? 0
        return max(0, days / 7)
    }

    static func insight(store: FitStore) -> (title: String, body: String, type: InsightType) {
        let workouts = store.workouts.count
        let streak = store.streak
        let todayCal = store.todayCalories
        let todayProt = store.todayProtein
        let hour = Calendar.current.component(.hour, from: Date())
        let measurements = store.measurements
        let energy = store.todayCheckIn?.energy ?? "good"

        // Injury reminder
        if workouts < 4 {
            return ("Start Smart", "Your first 3–4 sessions: go lighter than you think. Rebuild form before adding load. Your right shoulder and lower back need to re-adapt gradually.", .tip)
        }
        // Low energy adjustment
        if energy == "low" {
            return ("Low Energy Detected", "Reduce all working weights by 10–15% today. Focus on form, not load. A lower-intensity session still beats skipping.", .warning)
        }
        // Under-fuelled alert
        if hour > 14 && todayCal < 900 {
            return ("Under-Fuelled", "It's \(hour > 12 ? "afternoon" : "midday") and you've only had \(todayCal) kcal. You're under-fuelled for training. Eat a protein-heavy meal before your session.", .warning)
        }
        // Protein target not hit by evening
        if hour > 19 && todayProt < 120 {
            return ("Protein Gap", "You're at \(todayProt)g protein with \(170 - todayProt)g to go. Have eggs, dal, or paneer now — this directly affects muscle recovery overnight.", .warning)
        }
        // Progressive overload trigger
        if workouts > 0 && workouts % 5 == 0 {
            return ("Progressive Overload", "Every 5 sessions, try adding 2.5–5kg to your compound lifts. Your muscles have adapted — give them a new stimulus.", .tip)
        }
        // Weight trend positive
        if let lw = measurements.last?.weight, let fw = measurements.first?.weight, measurements.count >= 3, lw < fw - 1.5 {
            return ("Weight Trending Down", "You've lost ~\(String(format: "%.1f", fw - lw))kg since starting. Keep protein high so the weight loss stays fat, not muscle.", .success)
        }
        // Streak rewards
        if streak >= 14 { return ("Two Week Streak", "14 days of consistent logging. Muscle memory is fully re-engaged at this point. Add intensity this week.", .success) }
        if streak >= 7 { return ("One Week Streak", "7 days strong. Your body is re-adapting faster than you think. Stay consistent and the results will compound.", .success) }
        // Water reminder
        if store.waterGlasses < 4 && hour > 15 {
            return ("Hydration Check", "Only \(store.waterGlasses) glasses so far. Dehydration reduces strength by up to 10%. Drink 2 glasses now.", .warning)
        }
        // Massage reminder
        if workouts > 0 && workouts % 7 == 0 {
            return ("Recovery Time", "You've completed 7 sessions. This is a great time to book a deep tissue massage — focus on your right QL and posterior shoulder.", .tip)
        }
        return ("Stay Consistent", "Consistency is the only cheat code. Log today's session and meals — every data point makes your plan smarter.", .tip)
    }

    static func workoutAdjustment(store: FitStore) -> String? {
        let energy = store.todayCheckIn?.energy ?? "good"
        let workouts = store.workouts.count
        let weeks = weeksElapsed(store: store)
        if energy == "low" { return "Low energy — reduce weights 10–15%" }
        if energy == "high" && workouts > 5 { return "High energy — push for a PR today" }
        // Overload prompt only valid from week 4 onwards (not in the Foundation phase)
        if weeks >= 3 && workouts > 0 && workouts % 5 == 0 { return "Overload week — add 2.5–5kg to compounds" }
        return nil
    }

    // Smart calorie estimation from food name keywords (no API)
    static func estimateFromText(_ text: String) -> (calories: Int, protein: Int) {
        let lower = text.lowercased()
        var cal = 0, prot = 0

        // Count quantities
        let twoMatch = lower.contains("2 ") || lower.contains("two ")
        let threeMatch = lower.contains("3 ") || lower.contains("three ")
        let multiplier = threeMatch ? 3 : twoMatch ? 2 : 1

        for food in foodDB {
            if lower.contains(food.name.lowercased().components(separatedBy: " (").first ?? food.name.lowercased()) {
                cal += food.calories * multiplier
                prot += food.protein * multiplier
                break
            }
        }
        // Keyword fallbacks
        if cal == 0 {
            if lower.contains("dal") { cal += 155; prot += 12 }
            if lower.contains("roti") { let n = twoMatch ? 2 : threeMatch ? 3 : 1; cal += 100*n; prot += 3*n }
            if lower.contains("rice") || lower.contains("chawal") { cal += 200; prot += 4 }
            if lower.contains("egg") { let n = twoMatch ? 2 : threeMatch ? 3 : 1; cal += 70*n; prot += 6*n }
            if lower.contains("chicken") { cal += 250; prot += 40 }
            if lower.contains("paneer") { cal += 200; prot += 14 }
            if lower.contains("sabzi") || lower.contains("vegetable") { cal += 80; prot += 3 }
            if lower.contains("raita") { cal += 80; prot += 5 }
            if lower.contains("salad") { cal += 40; prot += 2 }
            if lower.contains("fruit") || lower.contains("apple") || lower.contains("banana") { cal += 85; prot += 1 }
            if lower.contains("oats") { cal += 160; prot += 6 }
            if lower.contains("protein") && lower.contains("shake") { cal += 130; prot += 25 }
        }
        return (max(cal, 50), max(prot, 1))
    }
}

enum InsightType { case tip, warning, success }

// MARK: - MODELS
struct WorkoutSet: Codable, Identifiable { var id = UUID(); var weight: Double; var reps: Int }
struct ExerciseLog: Codable, Identifiable { var id = UUID(); var name: String; var sets: [WorkoutSet] }
struct WorkoutEntry: Codable, Identifiable { var id = UUID(); var date: Date; var dayName: String; var exercises: [ExerciseLog] }
struct MealEntry: Codable, Identifiable { var id = UUID(); var date: Date; var mealType: String; var food: String; var calories: Int; var protein: Int }
struct Measurement: Codable, Identifiable { var id = UUID(); var date: Date; var weight: Double?; var waist: Double?; var chest: Double?; var note: String }
struct CheckIn: Codable, Identifiable { var id = UUID(); var date: Date; var mood: String; var emoji: String; var energy: String }
struct PersonalRecord: Codable, Identifiable { var id = UUID(); var exercise: String; var weight: Double; var reps: Int; var date: Date }

// MARK: - PLAN
struct DayPlan: Codable, Identifiable {
    var id = UUID()
    var name: String
    var icon: String
    var exercises: [String]
    var isRest: Bool
}

let defaultWeekPlan: [DayPlan] = [
    DayPlan(name:"Legs",icon:"figure.strengthtraining.traditional",exercises:["Goblet Squat","Leg Press","Hip Thrust","Leg Curl Machine","Calf Raises","Ab Wheel Rollout","Bird Dog"],isRest:false),
    DayPlan(name:"Push",icon:"arrow.up.circle",exercises:["Barbell Bench Press","Incline Dumbbell Press","Cable Lateral Raises","Overhead Dumbbell Press","Tricep Rope Pushdown","Dead Bug","Plank"],isRest:false),
    DayPlan(name:"Pull",icon:"arrow.down.circle",exercises:["Lat Pulldown","Seated Cable Row","Single-Arm Row","Face Pulls","Barbell Curl","Hammer Curls","Glute Bridge"],isRest:false),
    DayPlan(name:"Upper",icon:"figure.arms.open",exercises:["Dumbbell Flat Press","Cable Fly","Pull-Ups","Cable Row Wide Grip","EZ Bar Curl","Cable Tricep Pushdown","Hanging Leg Raises"],isRest:false),
    DayPlan(name:"Shoulders & Core",icon:"figure.core.training",exercises:["Arnold Press","Cable Lateral Raises","Rear Delt Fly","Shrugs","Cable Crunches","Hanging Leg Raises","Russian Twists"],isRest:false),
    DayPlan(name:"Rest",icon:"bed.double",exercises:[],isRest:true),
    DayPlan(name:"Full Rest",icon:"moon.zzz",exercises:[],isRest:true),
]

// MARK: - STORE
class FitStore: ObservableObject {
    @Published var workouts: [WorkoutEntry] = []
    @Published var meals: [MealEntry] = []
    @Published var measurements: [Measurement] = []
    @Published var checkIns: [CheckIn] = []
    @Published var waterGlasses: Int = 0
    @Published var prs: [PersonalRecord] = []
    @Published var weekPlan: [DayPlan] = defaultWeekPlan

    private let sharedDefaults = UserDefaults(suiteName: "group.com.sush.MyFitnessBuddy")

    init() { load(); resetWater(); recalcStreak(); syncToWidget() }

    var todayPlan: DayPlan { weekPlan[(Calendar.current.component(.weekday, from: Date()) + 5) % 7] }
    var tomorrowPlan: DayPlan { weekPlan[((Calendar.current.component(.weekday, from: Date()) + 5) % 7 + 1) % 7] }
    var todayWorkout: WorkoutEntry? { workouts.first { Calendar.current.isDateInToday($0.date) } }
    var todayMeals: [MealEntry] { meals.filter { Calendar.current.isDateInToday($0.date) } }
    var todayCheckIn: CheckIn? { checkIns.first { Calendar.current.isDateInToday($0.date) } }
    var todayCalories: Int { todayMeals.reduce(0){$0+$1.calories} }
    var todayProtein: Int { todayMeals.reduce(0){$0+$1.protein} }
    @Published private var cachedStreak: Int = 0
    var streak: Int { cachedStreak }
    func recalcStreak() {
        var c = 0; var d = Date(); let cal = Calendar.current
        while true {
            if workouts.contains(where:{cal.isDate($0.date,inSameDayAs:d)}) || meals.contains(where:{cal.isDate($0.date,inSameDayAs:d)}) { c+=1; d=cal.date(byAdding:.day,value:-1,to:d)! } else { break }
        }
        cachedStreak = c
    }

    private var widgetReloadTask: DispatchWorkItem?
    func syncToWidget() {
        sharedDefaults?.set(todayWorkout != nil, forKey: "todayWorkoutLogged")
        sharedDefaults?.set(waterGlasses, forKey: "waterGlasses")
        sharedDefaults?.set(8, forKey: "waterGoal")
        sharedDefaults?.set(todayPlan.name, forKey: "todayPlanName")
        sharedDefaults?.set(todayPlan.icon, forKey: "todayPlanIcon")
        sharedDefaults?.set(tomorrowPlan.name, forKey: "tomorrowPlanName")
        sharedDefaults?.set(tomorrowPlan.icon, forKey: "tomorrowPlanIcon")
        sharedDefaults?.set(Date().isoDate, forKey: "dataDate")
        widgetReloadTask?.cancel()
        let task = DispatchWorkItem { WidgetCenter.shared.reloadTimelines(ofKind: "FitnessLockScreenWidget") }
        widgetReloadTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: task)
    }

    func addCheckIn(mood: String, emoji: String, energy: String) {
        checkIns.removeAll{Calendar.current.isDateInToday($0.date)}
        checkIns.append(CheckIn(date:Date(),mood:mood,emoji:emoji,energy:energy)); save()
    }
    func saveWorkout(_ w: WorkoutEntry) {
        workouts.removeAll{Calendar.current.isDateInToday($0.date)}
        workouts.append(w)
        updatePRs(from: w)
        save()
        recalcStreak()
        syncToWidget()
    }
    func addMeal(_ m: MealEntry) { meals.append(m); save(); recalcStreak(); syncToWidget() }
    func deleteMeal(_ m: MealEntry) { meals.removeAll{$0.id==m.id}; save(); recalcStreak(); syncToWidget() }
    func addMeasurement(_ m: Measurement) { measurements.append(m); save() }
    func addWater() { if waterGlasses < 8 { waterGlasses += 1; saveWater(); syncToWidget() } }

    func updatePRs(from workout: WorkoutEntry) {
        for ex in workout.exercises {
            if let bestSet = ex.sets.max(by: { $0.weight < $1.weight }) {
                let existing = prs.first { $0.exercise == ex.name }
                if existing == nil || bestSet.weight > (existing?.weight ?? 0) {
                    prs.removeAll { $0.exercise == ex.name }
                    prs.append(PersonalRecord(exercise: ex.name, weight: bestSet.weight, reps: bestSet.reps, date: Date()))
                }
            }
        }
        save()
    }

    // Last logged weight for a given exercise
    func lastWeight(for exercise: String) -> Double? {
        for workout in workouts.reversed() {
            if let ex = workout.exercises.first(where: { $0.name == exercise }),
               let best = ex.sets.max(by: { $0.weight < $1.weight }) {
                return best.weight
            }
        }
        return nil
    }

    func suggestedWeight(for exercise: String) -> String {
        guard let last = lastWeight(for: exercise) else { return "Start light" }
        let workoutsSince = workouts.suffix(5).filter { $0.exercises.contains(where: { $0.name == exercise }) }.count
        if workoutsSince >= 3 { return "\(Int(last + 2.5))kg (+2.5)" }
        return "\(Int(last))kg"
    }

    func resetWater() {
        let saved = UserDefaults.standard.string(forKey:"water_date") ?? ""
        waterGlasses = saved == Date().isoDate ? UserDefaults.standard.integer(forKey:"water_count") : 0
    }
    func saveWater() { UserDefaults.standard.set(waterGlasses,forKey:"water_count"); UserDefaults.standard.set(Date().isoDate,forKey:"water_date") }

    func savePlan() { enc(weekPlan,"plan") }
    func resetPlan() { weekPlan = defaultWeekPlan; savePlan() }

    func save() { enc(workouts,"w"); enc(meals,"m"); enc(measurements,"ms"); enc(checkIns,"ci"); enc(prs,"prs") }
    func load() { workouts=dec([WorkoutEntry].self,"w") ?? []; meals=dec([MealEntry].self,"m") ?? []; measurements=dec([Measurement].self,"ms") ?? []; checkIns=dec([CheckIn].self,"ci") ?? []; prs=dec([PersonalRecord].self,"prs") ?? []; weekPlan=dec([DayPlan].self,"plan") ?? defaultWeekPlan }
    private func enc<T:Encodable>(_ v:T,_ k:String){if let d=try? JSONEncoder().encode(v){UserDefaults.standard.set(d,forKey:"fit3_\(k)")}}
    private func dec<T:Decodable>(_ t:T.Type,_ k:String)->T?{guard let d=UserDefaults.standard.data(forKey:"fit3_\(k)")else{return nil};return try? JSONDecoder().decode(t,from:d)}
}

// MARK: - NOTIFICATIONS
class NotifManager: ObservableObject {
    func request() { UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound,.badge]){_,_ in} }
    func scheduleAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        // Water every 2hrs
        for h in stride(from: 8, through: 22, by: 2) {
            let c = UNMutableNotificationContent(); c.title = "Drink Water"; c.body = "Stay on target — 8 glasses a day accelerates fat loss and recovery."; c.sound = .default
            var dc = DateComponents(); dc.hour = h; dc.minute = 0
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:"w\(h)",content:c,trigger:UNCalendarNotificationTrigger(dateMatching:dc,repeats:true)))
        }
        // Morning workout
        let c2 = UNMutableNotificationContent(); c2.title = "Training Day"; c2.body = "Your plan is ready. Open the app to see today's session and log your meals."; c2.sound = .default
        var dc2 = DateComponents(); dc2.hour = 7; dc2.minute = 30
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:"workout_am",content:c2,trigger:UNCalendarNotificationTrigger(dateMatching:dc2,repeats:true)))
        // Evening protein check
        let c3 = UNMutableNotificationContent(); c3.title = "Protein Check"; c3.body = "Have you hit 170g protein today? Log your meals to stay on track."; c3.sound = .default
        var dc3 = DateComponents(); dc3.hour = 20; dc3.minute = 0
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:"protein_pm",content:c3,trigger:UNCalendarNotificationTrigger(dateMatching:dc3,repeats:true)))
    }
}

// MARK: - APP ENTRY
@main
struct FitAppApp: App {
    @StateObject var store = FitStore()
    @StateObject var notif = NotifManager()
    @StateObject var healthKit = HealthKitManager()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(notif)
                .environmentObject(healthKit)
                .preferredColorScheme(.dark)
                .onAppear { notif.request(); notif.scheduleAll() }
                .task {
                    let authorized = await healthKit.requestAuthorization()
                    if authorized {
                        await healthKit.fetchTodaySteps()
                        healthKit.startObservingSteps()
                    }
                }
        }
    }
}

struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = 0
    @State private var showTimer = false
    @State private var restTimer = RestTimerModel()
    var body: some View {
        ZStack {
            TabView(selection: $tab) {
                HomeView(selectedTab: $tab).tabItem { Label("Today", systemImage: "circle.dotted") }.tag(0)
                WorkoutView(showTimer: $showTimer, restTimer: restTimer).tabItem { Label("Train", systemImage: "dumbbell") }.tag(1)
                NutritionView().tabItem { Label("Nutrition", systemImage: "leaf") }.tag(2)
                ProgressView2().tabItem { Label("Progress", systemImage: "chart.xyaxis.line") }.tag(3)
                InsightsView().tabItem { Label("Insights", systemImage: "lightbulb") }.tag(4)
            }
            .tint(DS.accent)

            if showTimer {
                RestTimerOverlay(timer: restTimer, isPresented: $showTimer)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { restTimer.refreshFromBackground() }
            if phase == .background { restTimer.appDidEnterBackground() }
        }
    }
}

// MARK: - LOGO
struct AppLogoHeader: View {
    var body: some View {
        HStack {
            Text("MFB")
                .font(.custom("Georgia", size: 13).weight(.bold))
                .tracking(3)
                .foregroundColor(DS.accent)
            Spacer()
        }
    }
}

// MARK: - STEPS CARD
struct StepsCard: View {
    @EnvironmentObject var healthKit: HealthKitManager
    var progress: Double { min(1.0, Double(healthKit.todaySteps) / Double(healthKit.stepGoal)) }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().stroke(DS.border, lineWidth: 5)
                Circle().trim(from: 0, to: progress)
                    .stroke(DS.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.8), value: progress)
                Image(systemName: "figure.walk")
                    .font(.system(size: 16))
                    .foregroundColor(DS.accent)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("STEPS").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                Text("\(healthKit.todaySteps.formatted())")
                    .font(.system(size: 17, weight: .bold)).foregroundColor(DS.textPrimary)
                Text("of \(healthKit.stepGoal.formatted()) goal")
                    .font(DS.Font.caption).foregroundColor(DS.textSecondary)
            }

            Spacer()

            Text("\(Int(progress * 100))%")
                .font(.system(size: 20, weight: .black))
                .foregroundColor(progress >= 1.0 ? DS.accent : DS.textSecondary)
        }
        .padding(14)
        .background(DS.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth: 1))
    }
}

// MARK: - HOME
struct HomeView: View {
    @EnvironmentObject var store: FitStore
    @Binding var selectedTab: Int
    var greet: String { let h = Calendar.current.component(.hour, from: Date()); return h < 12 ? "Morning" : h < 17 ? "Afternoon" : "Evening" }

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {

                        // Logo + Header
                        AppLogoHeader()

                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Good \(greet)").font(DS.Font.micro).tracking(3).foregroundColor(DS.textTertiary)
                                Text("Your Plan.").font(DS.Font.display).foregroundColor(DS.textPrimary)
                            }
                            Spacer()
                            VStack(spacing: 2) {
                                Text("\(store.streak)").font(.system(size: 24, weight: .black)).foregroundColor(DS.accent)
                                Text("DAY\nSTREAK").font(DS.Font.micro).tracking(1).foregroundColor(DS.textTertiary).multilineTextAlignment(.center)
                            }
                            .padding(10).background(DS.accentDim).clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        // Check-in
                        if store.todayCheckIn == nil { CheckInCard() }
                        else {
                            HStack(spacing: 10) {
                                Text(store.todayCheckIn!.emoji).font(.system(size: 18))
                                Text("Checked in · \(store.todayCheckIn!.mood)").font(DS.Font.caption).foregroundColor(DS.textSecondary)
                                Spacer()
                            }
                            .padding(12).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
                            .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth: 1))
                        }

                        // Smart insight
                        SmartInsightCard()

                        // Water intake reminder
                        WaterCard()

                        // Steps counter
                        StepsCard()

                        // Today's session
                        TodaySessionCard(selectedTab: $selectedTab)

                        // This week tracker
                        WeekMapCard()

                        Spacer(minLength: 30)
                    }.padding(20)
                }
            }.navigationBarHidden(true)
        }
    }
}

struct CheckInCard: View {
    @EnvironmentObject var store: FitStore
    let moods: [(String,String,String)] = [("😴","Tired","low"),("😐","Okay","mid"),("😊","Good","good"),("🔥","Beast","high")]
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("HOW ARE YOU FEELING?").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
            HStack(spacing: 8) {
                ForEach(moods, id:\.0) { em,label,energy in
                    Button { store.addCheckIn(mood:label, emoji:em, energy:energy) } label: {
                        VStack(spacing: 5) {
                            Text(em).font(.system(size: 24))
                            Text(label).font(DS.Font.micro).foregroundColor(DS.textSecondary)
                        }
                        .frame(maxWidth:.infinity).padding(.vertical, 12)
                        .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                        .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                    }
                }
            }
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

struct SmartInsightCard: View {
    @EnvironmentObject var store: FitStore
    var body: some View {
        let insight = PlanEngine.insight(store: store)
        let bg: Color = insight.type == .warning ? DS.warn.opacity(0.10) : insight.type == .success ? DS.accent.opacity(0.08) : DS.accentDim
        let fg: Color = insight.type == .warning ? DS.warn : insight.type == .success ? DS.accent : DS.accent
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.type == .warning ? "exclamationmark.triangle" : insight.type == .success ? "checkmark.circle" : "sparkles")
                .foregroundColor(fg).font(.system(size: 15))
            VStack(alignment: .leading, spacing: 4) {
                Text(insight.title).font(DS.Font.caption).foregroundColor(fg)
                Text(insight.body).font(DS.Font.body).foregroundColor(DS.textSecondary).fixedSize(horizontal:false,vertical:true)
            }
        }
        .padding(14).background(bg).clipShape(RoundedRectangle(cornerRadius: DS.radius))
    }
}

struct TodaySessionCard: View {
    @EnvironmentObject var store: FitStore
    @Binding var selectedTab: Int

    // Natural-language intention sentence derived from the plan name
    private func intention(for plan: DayPlan) -> String {
        let name = plan.name.lowercased()
        if name.contains("leg") { return "Today, you'll build your legs — quads, hamstrings, and glutes." }
        if name.contains("push") { return "Today, you'll push — chest, shoulders, and triceps." }
        if name.contains("pull") { return "Today, you'll pull — back, biceps, and rear delts." }
        if name.contains("upper") { return "Today, you'll train your full upper body." }
        if name.contains("shoulder") && name.contains("core") { return "Today, you'll hit shoulders and core." }
        if name.contains("shoulder") { return "Today, you'll focus on shoulders." }
        if name.contains("core") { return "Today, you'll work your core." }
        if name.contains("full") { return "Today, you'll hit the full body." }
        if name.contains("cardio") { return "Today, you'll get your cardio in." }
        return "Today, you'll train \(plan.name.lowercased())."
    }

    var body: some View {
        let plan = store.todayPlan
        let logged = store.todayWorkout != nil
        let isRestDay = plan.exercises.isEmpty
        let overload = PlanEngine.workoutAdjustment(store: store)

        Button { if !isRestDay { selectedTab = 1 } } label: {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("TODAY'S SESSION").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                        Label(plan.name, systemImage: plan.icon).font(DS.Font.title).foregroundColor(DS.textPrimary)
                    }
                    Spacer()
                    if logged {
                        Label("Done", systemImage: "checkmark")
                            .font(DS.Font.micro).tracking(1)
                            .foregroundColor(DS.accentText)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(DS.accent).clipShape(Capsule())
                    } else if !isRestDay {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(DS.textTertiary)
                    }
                }

                // Intention / rest sentence
                Text(isRestDay ? "Rest · Walk · Massage · Recover" : intention(for: plan))
                    .font(DS.Font.body)
                    .foregroundColor(DS.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                // Overload week label
                if let adj = overload, !isRestDay {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(DS.accent)
                        Text(adj)
                            .font(DS.Font.caption)
                            .foregroundColor(DS.accent)
                    }
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(DS.accentDim)
                    .clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DS.surface)
            .clipShape(RoundedRectangle(cornerRadius: DS.radius))
            .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct NutritionRingCard: View {
    @EnvironmentObject var store: FitStore
    var body: some View {
        let cal = store.todayCalories; let calT = 2100
        let prot = store.todayProtein; let protT = 170
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(DS.border, lineWidth:7)
                Circle().trim(from:0, to: min(1.0, Double(cal)/Double(calT)))
                    .stroke(DS.accent, style:StrokeStyle(lineWidth:7, lineCap:.round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration:0.8), value: cal)
                VStack(spacing:1) {
                    Text("\(cal)").font(.system(size:17,weight:.black)).foregroundColor(DS.textPrimary)
                    Text("kcal").font(DS.Font.micro).foregroundColor(DS.textTertiary)
                }
            }.frame(width:76,height:76)
            VStack(alignment:.leading,spacing:10) {
                MiniBar(label:"Protein",val:prot,target:protT,unit:"g",color:DS.blue)
                MiniBar(label:"Meals",val:store.todayMeals.count,target:4,unit:"",color:DS.accent)
                MiniBar(label:"Water",val:store.waterGlasses,target:8,unit:"gl",color:.cyan)
            }.frame(maxWidth:.infinity)
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

struct MiniBar: View {
    let label:String; let val:Int; let target:Int; let unit:String; let color:Color
    var pct: Double { min(1.0, Double(val)/Double(target)) }
    var body: some View {
        VStack(alignment:.leading,spacing:4) {
            HStack { Text(label).font(DS.Font.caption).foregroundColor(DS.textSecondary); Spacer()
                Text("\(val)/\(target)\(unit)").font(DS.Font.mono).foregroundColor(pct>=1 ? DS.accent : DS.textSecondary)
            }
            GeometryReader { g in ZStack(alignment:.leading) {
                RoundedRectangle(cornerRadius:2).fill(DS.border).frame(height:3)
                RoundedRectangle(cornerRadius:2).fill(pct>=1 ? DS.accent : color).frame(width:g.size.width*pct,height:3)
                    .animation(.easeOut(duration:0.6),value:pct)
            }}.frame(height:3)
        }
    }
}

struct WaterCard: View {
    @EnvironmentObject var store: FitStore
    var body: some View {
        HStack(spacing:12) {
            Image(systemName:"drop.fill").foregroundColor(.cyan).font(.system(size:18))
            VStack(alignment:.leading,spacing:2) {
                Text("WATER").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                Text("\(store.waterGlasses)/8 glasses").font(DS.Font.body).foregroundColor(DS.textPrimary)
            }
            Spacer()
            HStack(spacing:5) {
                ForEach(0..<8,id:\.self) { i in
                    RoundedRectangle(cornerRadius:2).fill(i < store.waterGlasses ? Color.cyan : DS.border).frame(width:8,height:16)
                        .animation(.easeOut(duration:0.2),value:store.waterGlasses)
                }
            }
            Button { store.addWater() } label: {
                Image(systemName:"plus").font(.system(size:13,weight:.bold))
                    .foregroundColor(DS.accentText).frame(width:30,height:30).background(DS.accent).clipShape(Circle())
            }
        }
        .padding(14).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

struct WeekMapCard: View {
    @EnvironmentObject var store: FitStore
    var body: some View {
        let cal = Calendar.current; let todayIdx = (cal.component(.weekday,from:Date())+5)%7
        VStack(alignment:.leading,spacing:10) {
            Text("THIS WEEK").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
            HStack(spacing:6) {
                ForEach(0..<7,id:\.self) { i in
                    let plan = store.weekPlan[i]
                    let date = cal.date(byAdding:.day,value:i-todayIdx,to:Date())!
                    let done = store.workouts.contains{cal.isDate($0.date,inSameDayAs:date)}
                    let isToday = i==todayIdx
                    VStack(spacing:4) {
                        RoundedRectangle(cornerRadius:6)
                            .fill(isToday ? DS.accent : done ? DS.accentDim : DS.surface)
                            .frame(width:36,height:36)
                            .overlay(
                                Group {
                                    if plan.exercises.isEmpty {
                                        Text("—").font(.system(size:14))
                                    } else if done {
                                        Image(systemName:"checkmark").font(.system(size:12,weight:.bold))
                                    } else {
                                        Image(systemName:plan.icon).font(.system(size:14))
                                    }
                                }
                                .foregroundColor(isToday ? DS.accentText : done ? DS.accent : DS.textSecondary)
                            )
                        Text("D\(i+1)").font(DS.Font.micro).foregroundColor(isToday ? DS.textPrimary : DS.textTertiary)
                    }.frame(maxWidth:.infinity)
                }
            }
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

// MARK: - REST TIMER
@Observable
class RestTimerModel {
    var isRunning = false
    var remaining: Int = 120
    var duration: Int = 120
    var endTime: Date?
    var completed = false
    private var wentToBackground = false
    private var ticker: Timer?
    private let sharedDefaults = UserDefaults(suiteName: "group.com.sush.MyFitnessBuddy")

    func start() {
        completed = false
        wentToBackground = false
        let end = Date().addingTimeInterval(Double(duration))
        endTime = end
        remaining = duration
        isRunning = true
        syncTimerToWidget(end: end)
        scheduleNotification()
        startTicker()
    }

    func appDidEnterBackground() {
        wentToBackground = true
    }

    func stop() {
        isRunning = false
        endTime = nil
        ticker?.invalidate()
        ticker = nil
        clearTimerFromWidget()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["restTimerDone"])
    }

    func adjust(by delta: Int) {
        duration = max(15, duration + delta)
        if !isRunning { remaining = duration }
    }

    func refreshFromBackground() {
        ticker?.invalidate()
        ticker = nil
        guard let end = endTime else { return }
        let left = Int(end.timeIntervalSinceNow)
        if left <= 0 {
            remaining = 0
            isRunning = false
            endTime = nil
            clearTimerFromWidget()
            completed = true
        } else {
            remaining = left
            isRunning = true
            startTicker()
        }
    }

    private func finish() {
        guard endTime != nil else { return }
        let playSound = !wentToBackground
        remaining = 0
        isRunning = false
        endTime = nil
        ticker?.invalidate()
        ticker = nil
        clearTimerFromWidget()
        completed = true
        if playSound { AudioServicesPlaySystemSound(1005) }
    }

    private func startTicker() {
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] t in
            guard let self else { t.invalidate(); return }
            guard let end = self.endTime, self.isRunning else { t.invalidate(); return }
            let left = end.timeIntervalSinceNow
            if left <= 0 {
                t.invalidate()
                self.finish()
            } else {
                self.remaining = Int(ceil(left))
            }
        }
    }

    private func scheduleNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Rest Over"
        content.body = "Time to hit your next set!"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(duration), repeats: false)
        let request = UNNotificationRequest(identifier: "restTimerDone", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func syncTimerToWidget(end: Date) {
        sharedDefaults?.set(end.timeIntervalSince1970, forKey: "restTimerEnd")
        WidgetCenter.shared.reloadTimelines(ofKind: "FitnessLockScreenWidget")
    }

    private func clearTimerFromWidget() {
        sharedDefaults?.removeObject(forKey: "restTimerEnd")
        sharedDefaults?.synchronize()
        WidgetCenter.shared.reloadTimelines(ofKind: "FitnessLockScreenWidget")
    }

    var minutesPart: Int { remaining / 60 }
    var secondsPart: Int { remaining % 60 }
    var progress: Double { duration > 0 ? Double(remaining) / Double(duration) : 0 }
}

struct RestTimerOverlay: View {
    @Bindable var timer: RestTimerModel
    @Binding var isPresented: Bool
    @State private var expanded = false
    @State private var contentVisible = false
    @State private var pulse = false

    private var ringColor: Color {
        timer.remaining <= 10 && timer.isRunning ? DS.danger : DS.accent
    }

    var body: some View {
        GeometryReader { geo in
            let fabX = geo.size.width - 45
            let fabY = geo.size.height - 45

            ZStack {
                Circle()
                    .fill(DS.bg)
                    .frame(width: expanded ? max(geo.size.width, geo.size.height) * 2.5 : 50,
                           height: expanded ? max(geo.size.width, geo.size.height) * 2.5 : 50)
                    .position(x: fabX, y: fabY)

                if contentVisible {
                    ZStack {
                        Circle()
                            .fill(ringColor.opacity(pulse ? 0.08 : 0.02))
                            .frame(width: 360, height: 360)
                        Circle()
                            .fill(ringColor.opacity(pulse ? 0.05 : 0.01))
                            .frame(width: 500, height: 500)
                    }
                    .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)
                    .opacity(timer.isRunning ? 1 : 0)
                    .animation(.easeOut(duration: 0.3), value: timer.isRunning)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.4)

                    VStack(spacing: 0) {
                        Spacer()

                        ZStack {
                            Circle()
                                .stroke(DS.border.opacity(0.3), lineWidth: 8)
                                .frame(width: 260, height: 260)
                            Circle()
                                .trim(from: 0, to: timer.progress)
                                .stroke(ringColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .frame(width: 260, height: 260)
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 1), value: timer.remaining)

                            VStack(spacing: 8) {
                                Text(String(format: "%d:%02d", timer.minutesPart, timer.secondsPart))
                                    .font(.system(size: 72, weight: .thin, design: .monospaced))
                                    .foregroundColor(DS.textPrimary)
                                    .contentTransition(.numericText())
                                    .animation(.linear(duration: 0.3), value: timer.remaining)
                                Text(timer.remaining == 0 && !timer.isRunning ? "GO" : "rest")
                                    .font(timer.remaining == 0 && !timer.isRunning
                                        ? .system(size: 24, weight: .black, design: .rounded)
                                        : .system(size: 13, weight: .medium))
                                    .foregroundColor(timer.remaining == 0 && !timer.isRunning ? DS.accent : DS.textTertiary)
                                    .animation(.easeOut(duration: 0.3), value: timer.remaining == 0)
                            }
                        }

                        Spacer()

                        HStack(spacing: 24) {
                            Button { timer.adjust(by: -15) } label: {
                                Text("-15s")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(DS.textSecondary)
                                    .frame(width: 64, height: 44)
                                    .background(DS.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            Text("\(timer.duration / 60):\(String(format: "%02d", timer.duration % 60))")
                                .font(.system(size: 17, weight: .medium, design: .monospaced))
                                .foregroundColor(DS.textSecondary)
                            Button { timer.adjust(by: 15) } label: {
                                Text("+15s")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(DS.textSecondary)
                                    .frame(width: 64, height: 44)
                                    .background(DS.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        .padding(.bottom, 30)
                        .opacity(timer.isRunning ? 0 : 1)
                        .animation(.easeOut(duration: 0.2), value: timer.isRunning)

                        HStack(spacing: 16) {
                            Button {
                                if timer.isRunning { timer.stop() } else { timer.start() }
                                withAnimation(.easeInOut(duration: 1.4)) { pulse = timer.isRunning }
                            } label: {
                                Text(timer.isRunning ? "Stop" : "Start")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(timer.isRunning ? .white : DS.accentText)
                                    .frame(maxWidth: .infinity).frame(height: 54)
                                    .background(timer.isRunning ? DS.danger : DS.accent)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .animation(.easeOut(duration: 0.2), value: timer.isRunning)
                            }
                            Button { dismiss() } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(DS.textSecondary)
                                    .frame(width: 54, height: 54)
                                    .background(DS.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 50)
                    }
                    .transition(.opacity)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { expanded = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                withAnimation(.easeOut(duration: 0.25)) { contentVisible = true }
                if timer.isRunning { pulse = true }
            }
        }
        .onChange(of: timer.completed) { _, done in
            if done { autoDismiss() }
        }
    }

    private func autoDismiss() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            timer.completed = false
            withAnimation(.easeOut(duration: 0.2)) { contentVisible = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { expanded = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { isPresented = false }
            }
        }
    }

    private func dismiss() {
        timer.stop()
        timer.completed = false
        withAnimation(.easeOut(duration: 0.2)) { contentVisible = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { expanded = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { isPresented = false }
        }
    }
}

// MARK: - WORKOUT VIEW
struct WorkoutView: View {
    @EnvironmentObject var store: FitStore
    @State private var sets: [String:[WorkoutSet]] = [:]
    @State private var showHistory = false
    @State private var showEditPlan = false
    @Binding var showTimer: Bool
    var restTimer: RestTimerModel

    var plan: DayPlan { store.todayPlan }

    private func autoSave() {
        let exercises = plan.exercises.compactMap { name -> ExerciseLog? in
            guard let s = sets[name], !s.isEmpty else { return nil }
            return ExerciseLog(name: name, sets: s)
        }
        guard !exercises.isEmpty else { return }
        store.saveWorkout(WorkoutEntry(date: Date(), dayName: plan.name, exercises: exercises))
    }

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        if plan.isRest {
                            RestCard()
                        } else {
                            ForEach(plan.exercises, id:\.self) { ex in
                                ExerciseCard2(exercise:ex,
                                    lastWeight: store.lastWeight(for:ex),
                                    suggested: store.suggestedWeight(for:ex),
                                    pr: store.prs.first{$0.exercise==ex},
                                    sets: sets[ex] ?? [],
                                    onAdd: {
                                        sets[ex,default:[]].append(WorkoutSet(weight:0,reps:0))
                                        autoSave()
                                    },
                                    onUpdate: { idx,f,v in
                                        guard idx < (sets[ex]?.count ?? 0) else { return }
                                        if f=="w" { sets[ex]?[idx].weight = Double(v) ?? 0 }
                                        else { sets[ex]?[idx].reps = Int(v) ?? 0 }
                                        autoSave()
                                    },
                                    onRemove: { idx in
                                        sets[ex]?.remove(at:idx)
                                        autoSave()
                                    }
                                )
                            }
                        }
                        Spacer(minLength:30)
                    }.padding(.top,8).padding(.bottom,30)
                }
                .scrollDismissesKeyboard(.immediately)
                .onTapGesture { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }

                VStack {
                    Spacer()
                    if !plan.isRest {
                        Button { showTimer = true } label: {
                            Image(systemName: "timer")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(DS.accentText)
                                .frame(width: 50, height: 50)
                                .background(restTimer.isRunning ? DS.danger : DS.accent)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
                                .overlay {
                                    if restTimer.isRunning {
                                        Text("\(restTimer.remaining)")
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .foregroundColor(DS.textPrimary)
                                            .offset(y: 20)
                                    }
                                }
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
            .navigationTitle(plan.name).navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement:.navigationBarLeading) {
                    Button { showEditPlan=true } label: {
                        Image(systemName:"pencil.and.list.clipboard").foregroundColor(DS.accent)
                    }
                }
                ToolbarItem(placement:.navigationBarTrailing) {
                    Button("History") { showHistory=true }.foregroundColor(DS.accent)
                }
            }
            .sheet(isPresented:$showHistory) { HistoryView() }
            .sheet(isPresented:$showEditPlan) { EditPlanView() }
            .onAppear { loadSavedSets() }
        }
    }

    private func loadSavedSets() {
        guard sets.isEmpty, let workout = store.todayWorkout else { return }
        for ex in workout.exercises {
            sets[ex.name] = ex.sets
        }
    }
}

struct ExerciseCard2: View {
    let exercise: String
    let lastWeight: Double?
    let suggested: String
    let pr: PersonalRecord?
    let sets: [WorkoutSet]
    let onAdd: () -> Void
    let onUpdate: (Int, String, String) -> Void
    let onRemove: (Int) -> Void

    var body: some View {
        VStack(alignment:.leading, spacing:10) {
            HStack {
                Text(exercise).font(DS.Font.headline).foregroundColor(DS.textPrimary)
                Spacer()
                if let pr = pr {
                    Text("PR \(Int(pr.weight))×\(pr.reps)").font(DS.Font.micro).foregroundColor(DS.warn)
                }
                Button(action:onAdd) {
                    Image(systemName:"plus").font(.system(size:11,weight:.bold))
                        .foregroundColor(DS.accentText).frame(width:26,height:26)
                        .background(DS.accent).clipShape(Circle())
                }
            }
            if !sets.isEmpty {
                ForEach(Array(sets.enumerated()),id:\.offset) { idx,set in
                    HStack(spacing:6) {
                        Text("\(idx+1)").font(DS.Font.micro).foregroundColor(DS.textTertiary).frame(width:14)
                        TinyField(ph:"kg",val:set.weight==0 ? "" : String(format:"%g",set.weight)){onUpdate(idx,"w",$0)}
                        Text("×").font(DS.Font.micro).foregroundColor(DS.textTertiary)
                        TinyField(ph:"reps",val:set.reps==0 ? "" : "\(set.reps)"){onUpdate(idx,"r",$0)}
                        Spacer()
                        Button{onRemove(idx)} label:{Image(systemName:"xmark").font(.system(size:10)).foregroundColor(DS.textTertiary)}
                    }
                }
            } else {
                Text("Tap + to log").font(DS.Font.caption).foregroundColor(DS.textTertiary)
            }
        }
        .padding(12).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .padding(.horizontal)
    }
}

struct TinyField: View {
    let ph:String; let val:String; let onChange:(String)->Void
    @State private var text = ""
    @FocusState private var focused: Bool
    var body: some View {
        TextField(ph,text:$text).keyboardType(.decimalPad)
            .focused($focused)
            .font(DS.Font.mono).foregroundColor(DS.textPrimary)
            .multilineTextAlignment(.center).padding(.vertical,6).frame(maxWidth:.infinity)
            .background(DS.surfaceHigh).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
            .onAppear { text = val }
            .onChange(of: text) { _, newValue in onChange(newValue) }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focused = false }
                        .foregroundColor(DS.accent)
                }
            }
    }
}

struct RestCard: View {
    var body: some View {
        VStack(spacing:14) {
            Image(systemName:"moon.zzz").font(.system(size:40)).foregroundColor(DS.accent)
            Text("Rest Day").font(DS.Font.title).foregroundColor(DS.textPrimary)
            Text("Walk · Massage · Mobility\nLet your muscles rebuild.").font(DS.Font.body).foregroundColor(DS.textSecondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth:.infinity).padding(40)
        .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
        .padding(.horizontal)
    }
}

struct HistoryView: View {
    @EnvironmentObject var store: FitStore
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators:false) {
                    VStack(spacing:10) {
                        if store.workouts.isEmpty { Text("No workouts yet.").foregroundColor(DS.textTertiary).padding(.top,40) }
                        ForEach(store.workouts.reversed()) { w in
                            VStack(alignment:.leading,spacing:8) {
                                HStack { Text(w.dayName).font(DS.Font.headline).foregroundColor(DS.textPrimary); Spacer(); Text(w.date.shortDate).font(DS.Font.caption).foregroundColor(DS.textTertiary) }
                                ForEach(w.exercises) { ex in
                                    HStack {
                                        Text(ex.name).font(DS.Font.caption).foregroundColor(DS.textSecondary)
                                        Spacer()
                                        Text(ex.sets.map{"\(Int($0.weight))×\($0.reps)"}.joined(separator:", ")).font(DS.Font.mono).foregroundColor(DS.accent).lineLimit(1)
                                    }
                                }
                            }
                            .padding(14).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
                            .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
                            .padding(.horizontal)
                        }
                        Spacer(minLength:30)
                    }.padding(.top,8)
                }
            }
            .navigationTitle("Workout History").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.navigationBarTrailing){ Button("Done"){dismiss()}.foregroundColor(DS.accent) } }
        }
    }
}

// MARK: - EDIT PLAN
struct EditPlanView: View {
    @EnvironmentObject var store: FitStore
    @Environment(\.dismiss) var dismiss
    @State private var showResetConfirm = false

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(Array(store.weekPlan.enumerated()), id:\.element.id) { idx, day in
                            NavigationLink(destination: EditDayView(dayIndex: idx)) {
                                HStack(spacing: 14) {
                                    Image(systemName: day.icon)
                                        .font(.system(size: 16))
                                        .foregroundColor(day.isRest ? DS.textTertiary : DS.accent)
                                        .frame(width: 32)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Day \(idx + 1) — \(day.name)")
                                            .font(DS.Font.headline).foregroundColor(DS.textPrimary)
                                        if day.isRest {
                                            Text("Rest day").font(DS.Font.caption).foregroundColor(DS.textTertiary)
                                        } else {
                                            Text("\(day.exercises.count) exercises")
                                                .font(DS.Font.caption).foregroundColor(DS.textSecondary)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(DS.textTertiary)
                                }
                                .padding(14).background(DS.surface)
                                .clipShape(RoundedRectangle(cornerRadius: DS.radius))
                                .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth: 1))
                            }
                            .padding(.horizontal)
                        }

                        Button { showResetConfirm = true } label: {
                            Label("Reset to Default Plan", systemImage: "arrow.counterclockwise")
                                .font(DS.Font.caption).foregroundColor(DS.danger)
                        }
                        .padding(.top, 16)
                        .alert("Reset Plan?", isPresented: $showResetConfirm) {
                            Button("Reset", role: .destructive) { store.resetPlan() }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This will replace your current plan with the default.")
                        }

                        Spacer(minLength: 30)
                    }.padding(.top, 8)
                }
            }
            .navigationTitle("Edit Plan").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(DS.accent)
                }
            }
        }
    }
}

struct EditDayView: View {
    @EnvironmentObject var store: FitStore
    let dayIndex: Int
    @State private var newExercise = ""

    var day: DayPlan { store.weekPlan[dayIndex] }

    var body: some View {
        ZStack { DS.bg.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Day name
                    VStack(alignment: .leading, spacing: 6) {
                        Text("DAY NAME").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                        TextField("Day name", text: Binding(
                            get: { store.weekPlan[dayIndex].name },
                            set: { store.weekPlan[dayIndex].name = $0; store.savePlan() }
                        ))
                        .font(DS.Font.body).foregroundColor(DS.textPrimary).padding(12)
                        .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                        .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth: 1))
                    }

                    // Rest toggle
                    HStack {
                        Text("Rest Day").font(DS.Font.body).foregroundColor(DS.textPrimary)
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { store.weekPlan[dayIndex].isRest },
                            set: {
                                store.weekPlan[dayIndex].isRest = $0
                                if $0 { store.weekPlan[dayIndex].exercises.removeAll() }
                                store.savePlan()
                            }
                        ))
                        .tint(DS.accent)
                    }
                    .padding(14).background(DS.surface)
                    .clipShape(RoundedRectangle(cornerRadius: DS.radius))
                    .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth: 1))

                    if !day.isRest {
                        // Exercises
                        VStack(alignment: .leading, spacing: 10) {
                            Text("EXERCISES").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)

                            ForEach(Array(day.exercises.enumerated()), id:\.offset) { idx, exercise in
                                HStack(spacing: 10) {
                                    Text("\(idx + 1)").font(DS.Font.mono).foregroundColor(DS.textTertiary).frame(width: 20)
                                    Text(exercise).font(DS.Font.body).foregroundColor(DS.textPrimary)
                                    Spacer()
                                    Button {
                                        if idx > 0 {
                                            store.weekPlan[dayIndex].exercises.swapAt(idx, idx - 1)
                                            store.savePlan()
                                        }
                                    } label: {
                                        Image(systemName: "arrow.up").font(.system(size: 11, weight: .semibold))
                                            .foregroundColor(idx > 0 ? DS.textSecondary : DS.textTertiary)
                                    }.disabled(idx == 0)
                                    Button {
                                        if idx < day.exercises.count - 1 {
                                            store.weekPlan[dayIndex].exercises.swapAt(idx, idx + 1)
                                            store.savePlan()
                                        }
                                    } label: {
                                        Image(systemName: "arrow.down").font(.system(size: 11, weight: .semibold))
                                            .foregroundColor(idx < day.exercises.count - 1 ? DS.textSecondary : DS.textTertiary)
                                    }.disabled(idx == day.exercises.count - 1)
                                    Button {
                                        store.weekPlan[dayIndex].exercises.remove(at: idx)
                                        store.savePlan()
                                    } label: {
                                        Image(systemName: "xmark.circle.fill").font(.system(size: 16))
                                            .foregroundColor(DS.danger.opacity(0.7))
                                    }
                                }
                                .padding(12).background(DS.surface)
                                .clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                                .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth: 1))
                            }

                            // Add exercise
                            HStack(spacing: 8) {
                                TextField("Add exercise", text: $newExercise)
                                    .font(DS.Font.body).foregroundColor(DS.textPrimary)
                                    .padding(12)
                                    .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                                    .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth: 1))
                                Button {
                                    let trimmed = newExercise.trimmingCharacters(in: .whitespaces)
                                    guard !trimmed.isEmpty else { return }
                                    store.weekPlan[dayIndex].exercises.append(trimmed)
                                    store.savePlan()
                                    newExercise = ""
                                } label: {
                                    Image(systemName: "plus").font(.system(size: 14, weight: .bold))
                                        .foregroundColor(DS.accentText).frame(width: 40, height: 40)
                                        .background(newExercise.trimmingCharacters(in: .whitespaces).isEmpty ? DS.surfaceHigh : DS.accent)
                                        .clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                                }
                                .disabled(newExercise.trimmingCharacters(in: .whitespaces).isEmpty)
                            }
                        }
                    }

                    Spacer(minLength: 30)
                }.padding(20)
            }
        }
        .navigationTitle("Day \(dayIndex + 1)").navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - NUTRITION VIEW
struct NutritionView: View {
    @EnvironmentObject var store: FitStore
    @State private var showAdd = false
    @State private var searchText = ""
    @State private var selectedCategory = "All"

    let categories = ["All","Dal","Bread","Rice","Eggs","Chicken","Dairy","Vegetables","Snacks","Fruits","Drinks"]
    let mealTypes = ["Breakfast","Lunch","Pre-Workout Snack","Dinner","Snack"]

    var filtered: [FoodItem] {
        foodDB.filter { item in
            (selectedCategory == "All" || item.category == selectedCategory) &&
            (searchText.isEmpty || item.name.lowercased().contains(searchText.lowercased()))
        }
    }

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators:false) {
                    VStack(spacing:16) {
                        // Macro summary
                        HStack(spacing:10) {
                            MacroBox(val:"\(store.todayCalories)",label:"Calories",target:"2100 kcal",color:DS.accent)
                            MacroBox(val:"\(store.todayProtein)g",label:"Protein",target:"170g",color:DS.blue)
                            MacroBox(val:"\(store.waterGlasses)",label:"Water",target:"8 glasses",color:.cyan)
                        }

                        // Today's meals
                        ForEach(mealTypes,id:\.self) { mt in
                            MealGroup(mealType:mt, meals:store.todayMeals.filter{$0.mealType==mt})
                        }

                        Divider().background(DS.border).padding(.vertical,4)

                        // Food database browser
                        VStack(alignment:.leading,spacing:12) {
                            Text("FOOD DATABASE").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                            // Search
                            HStack(spacing:8) {
                                Image(systemName:"magnifyingglass").foregroundColor(DS.textTertiary)
                                TextField("Search food...",text:$searchText).font(DS.Font.body).foregroundColor(DS.textPrimary)
                            }
                            .padding(12).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                            .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))

                            // Category pills
                            ScrollView(.horizontal,showsIndicators:false) {
                                HStack(spacing:8) {
                                    ForEach(categories,id:\.self) { c in
                                        Button { selectedCategory=c } label: {
                                            Text(c).font(DS.Font.caption)
                                                .foregroundColor(selectedCategory==c ? DS.accentText : DS.textSecondary)
                                                .padding(.horizontal,12).padding(.vertical,6)
                                                .background(selectedCategory==c ? DS.accent : DS.surface)
                                                .clipShape(Capsule())
                                                .overlay(Capsule().stroke(DS.border,lineWidth:selectedCategory==c ? 0:1))
                                        }
                                    }
                                }
                            }

                            ForEach(filtered.prefix(20)) { food in
                                FoodRow(food:food)
                            }
                        }
                        Spacer(minLength:30)
                    }.padding(20)
                }
            }
            .navigationTitle("Nutrition").navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement:.navigationBarTrailing) {
                    Button { showAdd=true } label: { Image(systemName:"plus").foregroundColor(DS.accent) }
                }
            }
            .sheet(isPresented:$showAdd) { AddMealView() }
        }
    }
}

struct MacroBox: View {
    let val:String; let label:String; let target:String; let color:Color
    var body: some View {
        VStack(alignment:.leading,spacing:5) {
            Text(val).font(.system(size:20,weight:.black)).foregroundColor(DS.textPrimary)
            Text(label).font(DS.Font.micro).tracking(1).foregroundColor(DS.textTertiary)
            Text(target).font(DS.Font.micro).foregroundColor(color)
        }
        .padding(12).frame(maxWidth:.infinity,alignment:.leading)
        .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
        .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
    }
}

struct MealGroup: View {
    @EnvironmentObject var store: FitStore
    let mealType: String; let meals: [MealEntry]
    var body: some View {
        VStack(alignment:.leading,spacing:6) {
            HStack {
                Text(mealType.uppercased()).font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                Spacer()
                let c = meals.reduce(0){$0+$1.calories}
                if c > 0 { Text("\(c) kcal").font(DS.Font.mono).foregroundColor(DS.textTertiary) }
            }
            if meals.isEmpty {
                Text("Not logged").font(DS.Font.caption).foregroundColor(DS.textTertiary)
                    .padding(10).frame(maxWidth:.infinity,alignment:.leading)
                    .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
            } else {
                ForEach(meals) { m in
                    HStack {
                        VStack(alignment:.leading,spacing:3) {
                            Text(m.food).font(DS.Font.body).foregroundColor(DS.textPrimary)
                            Text("\(m.calories) kcal · \(m.protein)g protein").font(DS.Font.caption).foregroundColor(DS.textTertiary)
                        }
                        Spacer()
                        Button{store.deleteMeal(m)} label:{Image(systemName:"xmark").font(.system(size:11)).foregroundColor(DS.textTertiary)}
                    }
                    .padding(12).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                }
            }
        }
    }
}

struct FoodRow: View {
    @EnvironmentObject var store: FitStore
    let food: FoodItem
    @State private var mealType = "Lunch"
    @State private var added = false
    var body: some View {
        HStack(spacing:12) {
            VStack(alignment:.leading,spacing:3) {
                Text(food.name).font(DS.Font.body).foregroundColor(DS.textPrimary)
                Text("\(food.calories) kcal · \(food.protein)g protein · \(food.serving)").font(DS.Font.caption).foregroundColor(DS.textTertiary)
            }
            Spacer()
            Button {
                store.addMeal(MealEntry(date:Date(),mealType:mealType,food:food.name,calories:food.calories,protein:food.protein))
                added = true
                DispatchQueue.main.asyncAfter(deadline:.now()+1.5){added=false}
            } label: {
                Image(systemName: added ? "checkmark" : "plus").font(.system(size:12,weight:.bold))
                    .foregroundColor(DS.accentText).frame(width:26,height:26)
                    .background(added ? DS.accent.opacity(0.6) : DS.accent).clipShape(Circle())
            }
        }
        .padding(12).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
        .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
    }
}

struct AddMealView: View {
    @EnvironmentObject var store: FitStore
    @Environment(\.dismiss) var dismiss
    @State private var mealType = "Lunch"
    @State private var food = ""; @State private var calories = ""; @State private var protein = ""
    let types = ["Breakfast","Lunch","Pre-Workout Snack","Dinner","Snack"]

    // Auto-estimate on food input
    var estimated: (calories:Int,protein:Int) { PlanEngine.estimateFromText(food) }

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                VStack(spacing:16) {
                    // Meal type
                    ScrollView(.horizontal,showsIndicators:false) {
                        HStack(spacing:8) {
                            ForEach(types,id:\.self) { t in
                                Button{mealType=t} label:{
                                    Text(t).font(DS.Font.caption)
                                        .foregroundColor(mealType==t ? DS.accentText : DS.textSecondary)
                                        .padding(.horizontal,14).padding(.vertical,8)
                                        .background(mealType==t ? DS.accent : DS.surface)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(DS.border,lineWidth:mealType==t ? 0:1))
                                }
                            }
                        }
                    }

                    VStack(alignment:.leading,spacing:6) {
                        Text("WHAT DID YOU EAT?").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                        TextField("e.g. Dal, 2 rotis, sabzi",text:$food)
                            .font(DS.Font.body).foregroundColor(DS.textPrimary).padding(12)
                            .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                            .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                            .onChange(of: food) { _, newFood in
                                if !newFood.isEmpty && calories.isEmpty {
                                    let est = PlanEngine.estimateFromText(newFood)
                                    if est.calories > 50 { calories = "\(est.calories)"; protein = "\(est.protein)" }
                                }
                            }
                        if !food.isEmpty {
                            Text("Auto-estimated: \(estimated.calories) kcal · \(estimated.protein)g protein")
                                .font(DS.Font.caption).foregroundColor(DS.accent)
                        }
                    }

                    HStack(spacing:12) {
                        VStack(alignment:.leading,spacing:6) {
                            Text("CALORIES").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                            TextField("kcal",text:$calories).keyboardType(.numberPad)
                                .font(DS.Font.mono).foregroundColor(DS.textPrimary).multilineTextAlignment(.center).padding(12)
                                .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                                .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                        }
                        VStack(alignment:.leading,spacing:6) {
                            Text("PROTEIN (G)").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                            TextField("g",text:$protein).keyboardType(.numberPad)
                                .font(DS.Font.mono).foregroundColor(DS.textPrimary).multilineTextAlignment(.center).padding(12)
                                .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                                .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                        }
                    }

                    Spacer()

                    Button {
                        let cal = Int(calories) ?? estimated.calories
                        let prot = Int(protein) ?? estimated.protein
                        store.addMeal(MealEntry(date:Date(),mealType:mealType,food:food,calories:cal,protein:prot))
                        dismiss()
                    } label: {
                        Text("Log Meal").font(DS.Font.headline).foregroundColor(DS.accentText)
                            .frame(maxWidth:.infinity).padding(.vertical,14)
                            .background(food.isEmpty ? DS.surfaceHigh : DS.accent)
                            .clipShape(RoundedRectangle(cornerRadius: DS.radius))
                    }.disabled(food.isEmpty)
                }.padding(20)
            }
            .navigationTitle("Log Meal").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement:.navigationBarLeading){Button("Cancel"){dismiss()}.foregroundColor(DS.textSecondary)} }
        }
    }
}

// MARK: - PROGRESS VIEW
struct ProgressView2: View {
    @EnvironmentObject var store: FitStore
    @State private var showAdd = false

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators:false) {
                    VStack(spacing:16) {
                        // Stats row
                        HStack(spacing:10) {
                            StatTile(val:"\(store.workouts.count)",label:"Workouts",icon:"dumbbell")
                            StatTile(val:"\(store.streak)",label:"Streak",icon:"flame")
                            StatTile(val:"\(store.meals.count)",label:"Meals",icon:"leaf")
                        }

                        // Adaptive plan card
                        AdaptiveCard()

                        // PRs
                        if !store.prs.isEmpty { PRCard() }

                        // Weight chart
                        if store.measurements.filter({$0.weight != nil}).count >= 2 { WeightChart() }

                        // Measurement history
                        VStack(alignment:.leading,spacing:10) {
                            Text("MEASUREMENTS").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                            if store.measurements.isEmpty {
                                Text("No measurements yet.").font(DS.Font.caption).foregroundColor(DS.textTertiary)
                            } else {
                                ForEach(store.measurements.reversed().prefix(10)) { m in
                                    HStack {
                                        Text(m.date.shortDate).font(DS.Font.mono).foregroundColor(DS.textTertiary).frame(width:55,alignment:.leading)
                                        if let w = m.weight { Text("\(Int(w))kg").font(DS.Font.body).foregroundColor(DS.textPrimary) }
                                        if let wa = m.waist { Text("W:\(Int(wa))").font(DS.Font.caption).foregroundColor(DS.textSecondary) }
                                        if let c = m.chest { Text("C:\(Int(c))").font(DS.Font.caption).foregroundColor(DS.textSecondary) }
                                        Spacer()
                                        if !m.note.isEmpty { Image(systemName:"note.text").font(.system(size:10)).foregroundColor(DS.textTertiary) }
                                    }
                                    .padding(12).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                                    .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                                }
                            }
                        }
                        Spacer(minLength:30)
                    }.padding(20)
                }
            }
            .navigationTitle("Progress").navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement:.navigationBarTrailing) {
                    Button{showAdd=true} label:{Image(systemName:"plus").foregroundColor(DS.accent)}
                }
            }
            .sheet(isPresented:$showAdd) { AddMeasView() }
        }
    }
}

struct StatTile: View {
    let val:String; let label:String; let icon:String
    var body: some View {
        VStack(spacing:6) {
            Image(systemName:icon).font(.system(size:16)).foregroundColor(DS.accent)
            Text(val).font(.system(size:22,weight:.black)).foregroundColor(DS.textPrimary)
            Text(label).font(DS.Font.micro).tracking(1).foregroundColor(DS.textTertiary)
        }
        .frame(maxWidth:.infinity).padding(.vertical,14)
        .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
        .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
    }
}

struct AdaptiveCard: View {
    @EnvironmentObject var store: FitStore
    var body: some View {
        let insight = PlanEngine.insight(store:store)
        VStack(alignment:.leading,spacing:10) {
            Label("ADAPTIVE PLAN",systemImage:"wand.and.stars").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
            Text(insight.title).font(DS.Font.headline).foregroundColor(DS.accent)
            Text(insight.body).font(DS.Font.body).foregroundColor(DS.textSecondary).fixedSize(horizontal:false,vertical:true)
        }
        .padding(16).background(DS.accentDim).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.accent.opacity(0.2),lineWidth:1))
    }
}

struct PRCard: View {
    @EnvironmentObject var store: FitStore
    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            Text("PERSONAL RECORDS").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
            ForEach(store.prs.prefix(6)) { pr in
                HStack {
                    Text(pr.exercise).font(DS.Font.body).foregroundColor(DS.textPrimary)
                    Spacer()
                    Text("\(Int(pr.weight))kg × \(pr.reps)").font(DS.Font.mono).foregroundColor(DS.warn)
                    Text(pr.date.shortDate).font(DS.Font.caption).foregroundColor(DS.textTertiary)
                }
            }
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

struct WeightChart: View {
    @EnvironmentObject var store: FitStore
    var data: [(Date,Double)] { store.measurements.compactMap{m in m.weight.map{(m.date,$0)}}.suffix(10) }
    var minW: Double { (data.map{$0.1}.min() ?? 90) - 1 }
    var maxW: Double { (data.map{$0.1}.max() ?? 100) + 1 }
    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            HStack {
                Text("WEIGHT TREND").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                Spacer()
                if let first = data.first?.1, let last = data.last?.1 {
                    let diff = last - first
                    Text(diff < 0 ? "\(String(format:"%.1f",diff))kg" : "+\(String(format:"%.1f",diff))kg")
                        .font(DS.Font.mono).foregroundColor(diff < 0 ? DS.accent : DS.danger)
                }
            }
            GeometryReader { g in
                ZStack {
                    ForEach([0.25,0.5,0.75],id:\.self) { f in
                        Path{p in p.move(to:CGPoint(x:0,y:g.size.height*f)); p.addLine(to:CGPoint(x:g.size.width,y:g.size.height*f))}
                            .stroke(DS.border,lineWidth:0.5)
                    }
                    if data.count >= 2 {
                        let pts = data.enumerated().map{i,d -> CGPoint in
                            CGPoint(x:g.size.width*CGFloat(i)/CGFloat(data.count-1),
                                    y:g.size.height*(1-CGFloat((d.1-minW)/(maxW-minW))))
                        }
                        Path{p in p.move(to:pts[0]); for pt in pts.dropFirst(){p.addLine(to:pt)}}
                            .stroke(DS.accent,lineWidth:2)
                        ForEach(Array(pts.enumerated()),id:\.offset){i,pt in
                            Circle().fill(DS.accent).frame(width:6,height:6).position(pt)
                            Text("\(Int(data[i].1))").font(DS.Font.micro).foregroundColor(DS.textTertiary).position(CGPoint(x:pt.x,y:pt.y-13))
                        }
                    }
                }
            }.frame(height:110)
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

struct AddMeasView: View {
    @EnvironmentObject var store: FitStore
    @Environment(\.dismiss) var dismiss
    @State private var weight=""; @State private var waist=""; @State private var chest=""; @State private var note=""
    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                VStack(spacing:16) {
                    HStack(spacing:10) {
                        SmallField(label:"WEIGHT (kg)",text:$weight)
                        SmallField(label:"WAIST (cm)",text:$waist)
                        SmallField(label:"CHEST (cm)",text:$chest)
                    }
                    VStack(alignment:.leading,spacing:6) {
                        Text("NOTE").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                        TextField("How do you feel?",text:$note).font(DS.Font.body).foregroundColor(DS.textPrimary).padding(12)
                            .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                            .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
                    }
                    Spacer()
                    Button{store.addMeasurement(Measurement(date:Date(),weight:Double(weight),waist:Double(waist),chest:Double(chest),note:note)); dismiss()} label: {
                        Text("Save").font(DS.Font.headline).foregroundColor(DS.accentText)
                            .frame(maxWidth:.infinity).padding(.vertical,14)
                            .background(DS.accent).clipShape(RoundedRectangle(cornerRadius: DS.radius))
                    }
                }.padding(20)
            }
            .navigationTitle("Log Measurements").navigationBarTitleDisplayMode(.inline)
            .toolbar{ToolbarItem(placement:.navigationBarLeading){Button("Cancel"){dismiss()}.foregroundColor(DS.textSecondary)}}
        }
    }
}

struct SmallField: View {
    let label:String; @Binding var text:String
    var body: some View {
        VStack(alignment:.leading,spacing:6) {
            Text(label).font(DS.Font.micro).tracking(1).foregroundColor(DS.textTertiary).minimumScaleFactor(0.6).lineLimit(1)
            TextField("—",text:$text).keyboardType(.decimalPad).font(DS.Font.mono).foregroundColor(DS.textPrimary)
                .multilineTextAlignment(.center).padding(12)
                .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
                .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(DS.border, lineWidth:1))
        }.frame(maxWidth:.infinity)
    }
}

// MARK: - INSIGHTS VIEW
struct InsightsView: View {
    @EnvironmentObject var store: FitStore

    var avgDailyCalories: Int {
        let days = Dictionary(grouping: store.meals) { m in m.date.isoDate }
        guard !days.isEmpty else { return 0 }
        let total = days.values.map { $0.reduce(0){$0+$1.calories} }.reduce(0,+)
        return total / days.count
    }

    var avgDailyProtein: Int {
        let days = Dictionary(grouping: store.meals) { m in m.date.isoDate }
        guard !days.isEmpty else { return 0 }
        let total = days.values.map { $0.reduce(0){$0+$1.protein} }.reduce(0,+)
        return total / days.count
    }

    var bestStreak: Int { store.streak }

    var totalVolume: Double {
        store.workouts.flatMap{$0.exercises}.flatMap{$0.sets}.reduce(0){$0 + $1.weight * Double($1.reps)}
    }

    var mostFrequentMeal: String {
        let foods = store.meals.map{$0.food}
        let freq = Dictionary(grouping:foods){$0}.mapValues{$0.count}
        return freq.max(by:{$0.value < $1.value})?.key ?? "—"
    }

    var injuryTips: [(String,String)] {[
        ("Right Shoulder", "Avoid heavy overhead pressing. Face pulls every session. Massage the posterior shoulder weekly."),
        ("Lower Back (QL)", "Use log-roll technique getting out of bed. Dead bug + glute bridge before every session. Deep tissue massage on the right QL monthly."),
        ("Anterior Pelvic Tilt", "Dead bug, bird dog, and glute bridge in every session actively corrects this over time. Reduce sitting hours."),
    ]}

    var body: some View {
        NavigationView {
            ZStack { DS.bg.ignoresSafeArea()
                ScrollView(showsIndicators:false) {
                    VStack(spacing:16) {

                        // Stats summary
                        VStack(alignment:.leading,spacing:12) {
                            Text("YOUR STATS").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                            LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:10) {
                                InsightTile(label:"Avg Daily Calories",val:"\(avgDailyCalories) kcal",target:"Target: 2100",ok:avgDailyCalories >= 1800 && avgDailyCalories <= 2300)
                                InsightTile(label:"Avg Daily Protein",val:"\(avgDailyProtein)g",target:"Target: 170g",ok:avgDailyProtein >= 140)
                                InsightTile(label:"Total Lift Volume",val:"\(Int(totalVolume/1000))K kg",target:"All time",ok:true)
                                InsightTile(label:"Current Streak",val:"\(store.streak) days",target:"Keep going!",ok:store.streak >= 3)
                            }
                        }

                        // Favourite food
                        if store.meals.count > 5 {
                            HStack(spacing:12) {
                                Image(systemName:"heart.fill").foregroundColor(DS.danger).font(.system(size:16))
                                VStack(alignment:.leading,spacing:3) {
                                    Text("MOST LOGGED MEAL").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                                    Text(mostFrequentMeal).font(DS.Font.body).foregroundColor(DS.textPrimary)
                                }
                            }
                            .padding(14).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
                            .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
                        }

                        // Weekly nutrition chart
                        WeeklyNutritionChart()

                        // Injury reminders
                        VStack(alignment:.leading,spacing:12) {
                            Text("INJURY MANAGEMENT").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                            ForEach(injuryTips,id:\.0) { title,body in
                                VStack(alignment:.leading,spacing:6) {
                                    Label(title,systemImage:"bandage").font(DS.Font.caption).foregroundColor(DS.warn)
                                    Text(body).font(DS.Font.body).foregroundColor(DS.textSecondary).fixedSize(horizontal:false,vertical:true)
                                }
                                .padding(14).background(DS.warn.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: DS.radius))
                                .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.warn.opacity(0.15),lineWidth:1))
                            }
                        }

                        // 12-week roadmap
                        RoadmapCard()

                        Spacer(minLength:30)
                    }.padding(20)
                }
            }
            .navigationTitle("Insights").navigationBarTitleDisplayMode(.large)
        }
    }
}

struct InsightTile: View {
    let label:String; let val:String; let target:String; let ok:Bool
    var body: some View {
        VStack(alignment:.leading,spacing:6) {
            Text(label).font(DS.Font.micro).tracking(1).foregroundColor(DS.textTertiary).lineLimit(2).minimumScaleFactor(0.8)
            Text(val).font(.system(size:18,weight:.black)).foregroundColor(ok ? DS.accent : DS.textPrimary)
            Text(target).font(DS.Font.micro).foregroundColor(ok ? DS.accent.opacity(0.7) : DS.textTertiary)
        }
        .padding(12).frame(maxWidth:.infinity,alignment:.leading)
        .background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radiusSm))
        .overlay(RoundedRectangle(cornerRadius: DS.radiusSm).stroke(ok ? DS.accent.opacity(0.2) : DS.border,lineWidth:1))
    }
}

struct WeeklyNutritionChart: View {
    @EnvironmentObject var store: FitStore
    var weekData: [(String,Int,Int)] {
        let cal = Calendar.current
        return (0..<7).map { offset in
            let d = cal.date(byAdding:.day,value:-(6-offset),to:Date())!
            let meals = store.meals.filter{cal.isDate($0.date,inSameDayAs:d)}
            let dow = ["Mo","Tu","We","Th","Fr","Sa","Su"][(cal.component(.weekday,from:d)+5)%7]
            return (dow, meals.reduce(0){$0+$1.calories}, meals.reduce(0){$0+$1.protein})
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            Text("7-DAY CALORIES").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
            HStack(alignment:.bottom,spacing:6) {
                ForEach(weekData,id:\.0) { day,cal,prot in
                    VStack(spacing:4) {
                        if cal > 0 { Text("\(cal)").font(.system(size:8)).foregroundColor(DS.textTertiary) }
                        RoundedRectangle(cornerRadius:4)
                            .fill(cal >= 1800 && cal <= 2300 ? DS.accent : cal > 0 ? DS.warn : DS.border)
                            .frame(height:max(4,CGFloat(cal)/2100*80))
                        Text(day).font(DS.Font.micro).foregroundColor(DS.textTertiary)
                    }.frame(maxWidth:.infinity)
                }
            }.frame(height:100)
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}

struct RoadmapCard: View {
    @EnvironmentObject var store: FitStore
    let phases: [(String,String,String,String)] = [
        ("Weeks 1–3","Foundation","Form, light weights, mobility, weekly massage","Soreness + back/shoulder improving"),
        ("Weeks 4–6","Build","Progressive overload, 25min cardio","Strength returning, first visible changes"),
        ("Weeks 7–9","Accelerate","Heavier compounds, if back pain-free add RDL","Waist reducing, upper body filling"),
        ("Weeks 10–12","Peak","Max overload, tighter diet","Strong recomposition visible"),
    ]
    var weeksElapsed: Int { PlanEngine.weeksElapsed(store: store) }

    var currentPhase: Int {
        switch weeksElapsed {
        case 0...2:  return 0   // Weeks 1–3
        case 3...5:  return 1   // Weeks 4–6
        case 6...8:  return 2   // Weeks 7–9
        default:     return 3   // Weeks 10–12
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Text("12-WEEK ROADMAP").font(DS.Font.micro).tracking(2).foregroundColor(DS.textTertiary)
                Spacer()
                Text("Week \(weeksElapsed + 1)")
                    .font(DS.Font.micro).tracking(1)
                    .foregroundColor(DS.accent)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(DS.accentDim)
                    .clipShape(Capsule())
            }
            ForEach(Array(phases.enumerated()),id:\.offset) { item in
                let i = item.offset
                let (weeks, title, focus, expect) = item.element
                HStack(alignment:.top,spacing:12) {
                    VStack(spacing:4) {
                        Circle().fill(i <= currentPhase ? DS.accent : DS.border).frame(width:10,height:10)
                        if i < 3 { Rectangle().fill(DS.border).frame(width:1,height:50) }
                    }
                    VStack(alignment:.leading,spacing:4) {
                        HStack {
                            Text(title).font(DS.Font.caption).foregroundColor(i == currentPhase ? DS.accent : DS.textSecondary)
                            Text(weeks).font(DS.Font.micro).foregroundColor(DS.textTertiary)
                        }
                        Text(focus).font(DS.Font.body).foregroundColor(DS.textSecondary).fixedSize(horizontal:false,vertical:true)
                        Text("→ \(expect)").font(DS.Font.caption).foregroundColor(DS.textTertiary).fixedSize(horizontal:false,vertical:true)
                    }
                    Spacer()
                }.padding(.bottom, i < 3 ? 0 : 0)
            }
        }
        .padding(16).background(DS.surface).clipShape(RoundedRectangle(cornerRadius: DS.radius))
        .overlay(RoundedRectangle(cornerRadius: DS.radius).stroke(DS.border, lineWidth:1))
    }
}
