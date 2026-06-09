import SwiftUI

@main
struct MOAApp: App {
    @StateObject private var store = MOAStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
