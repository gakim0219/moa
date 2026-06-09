import SwiftUI
import UIKit

struct ContentView: View {
    init() {
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithTransparentBackground()
        tabBarAppearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        tabBarAppearance.backgroundColor = UIColor.white.withAlphaComponent(0.66)
        tabBarAppearance.shadowColor = UIColor.clear

        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            AssetsView()
                .tabItem {
                    Label("Assets", systemImage: "square.stack.3d.up.fill")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(.moaAccent)
    }
}

#Preview {
    ContentView()
        .environmentObject(MOAStore())
}
