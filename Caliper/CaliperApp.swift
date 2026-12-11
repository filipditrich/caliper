import BackgroundTasks
import SwiftUI
import UIKit

@main
struct CaliperApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView(sync: HealthSync.shared, food: FoodStore.shared)
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    /// HealthKit background delivery relaunches the app without a scene, so observers must be
    /// registered here, not from a view. The food refresh task must also be registered before
    /// launch finishes.
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FoodSyncTask.register()
        Task { @MainActor in
            await HealthSync.shared.startObserving()
        }
        return true
    }
}

/// Periodic background refresh: picks up food entries logged on the Mac and writes them to
/// Apple Health. iOS decides when it runs (typically a few times a day).
enum FoodSyncTask {
    static let identifier = "me.ditrich.caliper.food-sync"

    static func register() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: identifier, using: .main) { task in
            schedule()
            // BGTask is not Sendable; it is only touched from the main queue it is delivered on.
            nonisolated(unsafe) let task = task
            let work = Task { @MainActor in
                await FoodStore.shared.refresh()
                task.setTaskCompleted(success: !Task.isCancelled)
            }
            task.expirationHandler = { work.cancel() }
        }
    }

    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
}
