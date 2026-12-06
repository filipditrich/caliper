import SwiftUI
import UIKit

@main
struct CaliperApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView(sync: HealthSync.shared)
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    /// HealthKit background delivery relaunches the app without a scene, so observers must be
    /// registered here, not from a view.
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        Task { @MainActor in
            await HealthSync.shared.startObserving()
        }
        return true
    }
}
