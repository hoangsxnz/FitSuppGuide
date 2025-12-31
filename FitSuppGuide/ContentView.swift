import SwiftUI

struct ContentView: View {
    @StateObject private var dataManager = DataManager()
    
    init() {
        // Customize TabBar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.appSurface)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            CompareView()
                .tabItem {
                    Label("Compare", systemImage: "chart.bar.fill")
                }
            
            // Advisor View placeholder logic
            Text("Advisor Coming Soon")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackground)
                .foregroundColor(.white)
                .tabItem {
                    Label("Advisor", systemImage: "person.fill.questionmark")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .environmentObject(dataManager)
        .preferredColorScheme(.dark)
        .tint(.appPrimary)
    }
}

// App Entry Point
@main
struct FitSuppGuideApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
