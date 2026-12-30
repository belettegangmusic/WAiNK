import SwiftUI

@main
struct WAiNKApp: App {
    @StateObject private var store = VehicleStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
