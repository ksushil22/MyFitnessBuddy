import Combine
import HealthKit
import WidgetKit

class HealthKitManager: ObservableObject {
    private let healthStore = HKHealthStore()
    @Published var todaySteps: Int = 0
    let stepGoal = 10_000

    private let sharedDefaults = UserDefaults(suiteName: "group.com.sush.MyFitnessBuddy")

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await healthStore.requestAuthorization(
                toShare: [],
                read: [HKQuantityType(.stepCount)]
            )
            return true
        } catch {
            return false
        }
    }

    func fetchTodaySteps() async {
        guard isAvailable else { return }
        let store = healthStore
        let stepType = HKQuantityType(.stepCount)
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay, end: Date(), options: .strictStartDate
        )

        let steps: Int = await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, _ in
                let count = Int(result?.sumQuantity()?.doubleValue(for: .count()) ?? 0)
                continuation.resume(returning: count)
            }
            store.execute(query)
        }

        todaySteps = steps
        syncStepsToSharedDefaults(steps)
        WidgetCenter.shared.reloadTimelines(ofKind: "FitnessLockScreenWidget")
    }

    func startObservingSteps() {
        guard isAvailable else { return }
        let store = healthStore
        let stepType = HKQuantityType(.stepCount)
        let query = HKObserverQuery(sampleType: stepType, predicate: nil) { [weak self] _, completionHandler, error in
            guard error == nil else {
                completionHandler()
                return
            }
            Task { @MainActor [weak self] in
                await self?.fetchTodaySteps()
                completionHandler()
            }
        }
        store.execute(query)
    }

    private func syncStepsToSharedDefaults(_ steps: Int) {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        sharedDefaults?.set(steps, forKey: "todaySteps")
        sharedDefaults?.set(stepGoal, forKey: "stepGoal")
        sharedDefaults?.set(f.string(from: Date()), forKey: "dataDate")
    }
}
