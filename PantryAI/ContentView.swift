import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            // Ensure background is always visible
            AppTheme.backgroundPrimary
                .ignoresSafeArea()
            
            TabView(selection: $selectedTab) {
                HomeView()
                    .tabItem {
                        Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                        Text("Home")
                    }
                    .tag(0)

                RecipeHistoryView()
                    .tabItem {
                        Image(systemName: selectedTab == 1 ? "clock.fill" : "clock")
                        Text("History")
                    }
                    .tag(1)

                FavoritesView()
                    .tabItem {
                        Image(systemName: selectedTab == 2 ? "heart.fill" : "heart")
                        Text("Favorites")
                    }
                    .tag(2)

                PreferencesView()
                    .tabItem {
                        Image(systemName: selectedTab == 3 ? "gearshape.fill" : "gearshape")
                        Text("Settings")
                    }
                    .tag(3)
            }
            .tint(AppTheme.primary)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Recipe.self, UserPreferences.self], inMemory: true)
}
