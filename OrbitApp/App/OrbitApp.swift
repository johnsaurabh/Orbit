import SwiftUI

@main
struct OrbitApp: App {
    @StateObject private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(container)
                .task {
                    await container.dashboardViewModel.bootstrap()
                }
        }
    }
}

