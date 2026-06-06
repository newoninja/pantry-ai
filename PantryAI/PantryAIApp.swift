import SwiftUI
import SwiftData

@main
struct PantryAIApp: App {
    let sharedModelContainer: ModelContainer
    
    init() {
        // Initialize API key from keychain or environment
        KeychainService.initializeAPIKey()
        
        // Create schema
        let schema = Schema([
            Recipe.self,
            UserPreferences.self,
            UsageTracker.self
        ])
        
        // Create ModelContainer with local storage
        do {
            let config = ModelConfiguration(schema: schema)
            sharedModelContainer = try ModelContainer(for: schema, configurations: [config])
            print("✅ SwiftData ModelContainer initialized successfully")
        } catch {
            print("❌ ModelContainer failed: \(error)")
            print("   Full error: \(error)")
            
            // Try in-memory as fallback
            do {
                let inMemoryConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                sharedModelContainer = try ModelContainer(for: schema, configurations: [inMemoryConfig])
                print("✅ Using in-memory storage")
            } catch {
                print("❌ CRITICAL: All ModelContainer attempts failed")
                print("   Final error: \(error)")
                fatalError("SwiftData initialization failed: \(error)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(AppearanceManager.shared.colorScheme)
        }
        .modelContainer(sharedModelContainer)
    }
}
