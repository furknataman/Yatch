import SwiftUI
import SwiftData

@main
struct HelmApp: App {

    // MARK: - State

    @State private var localizationManager = LocalizationManager()
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "helm_onboarding_complete")

    // MARK: - SwiftData

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Boat.self,
            Equipment.self,
            MaintenanceLog.self,
            Trip.self,
            TripWaypoint.self,
            Document.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    // MARK: - Body

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    MainTabView()
                } else {
                    SplashView(onComplete: {
                        hasCompletedOnboarding = true
                        UserDefaults.standard.set(true, forKey: "helm_onboarding_complete")
                    })
                }
            }
            .environment(localizationManager)
            .environment(\.layoutDirection, localizationManager.layoutDirection)
            .preferredColorScheme(.dark)
        }
        .modelContainer(sharedModelContainer)
    }
}

// MARK: - Main Tab View

struct MainTabView: View {

    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(String(localized: "Dashboard"), systemImage: "helm", value: 0) {
                DashboardView()
            }
            Tab(String(localized: "Garage"), systemImage: "wrench.and.screwdriver", value: 1) {
                EquipmentGridView()
            }
            Tab(String(localized: "Logbook"), systemImage: "book.closed", value: 2) {
                LogbookListView()
            }
            Tab(String(localized: "Reports"), systemImage: "doc.richtext", value: 3) {
                ReportCenterView()
            }
            Tab(String(localized: "Settings"), systemImage: "gearshape", value: 4) {
                SettingsView()
            }
        }
        .tint(HelmColors.seafoam)
    }
}
