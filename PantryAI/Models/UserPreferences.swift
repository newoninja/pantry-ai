import Foundation
import SwiftData

@Model
final class UserPreferences {
    var id: UUID
    var dietTypeRaw: String
    var allergiesJSON: String
    var cuisinePreferenceRaw: String
    var calorieMin: Int?
    var calorieMax: Int?
    var appearanceModeRaw: String
    
    // Helper to get diet type
    func getDietType() -> DietType {
        DietType(rawValue: dietTypeRaw) ?? .none
    }
    
    // Helper to get cuisine preference
    func getCuisinePreference() -> CuisineType {
        CuisineType(rawValue: cuisinePreferenceRaw) ?? .any
    }
    
    // Helper to get appearance mode
    func getAppearanceMode() -> AppearanceMode {
        AppearanceMode(rawValue: appearanceModeRaw) ?? .system
    }
    
    // Helper to get allergies from JSON
    func getAllergies() -> [Allergy] {
        guard let data = allergiesJSON.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([Allergy].self, from: data) else {
            return []
        }
        return decoded
    }
    
    // Helper to update allergies
    func updateAllergies(_ allergies: [Allergy]) {
        if let encoded = try? JSONEncoder().encode(allergies),
           let jsonString = String(data: encoded, encoding: .utf8) {
            allergiesJSON = jsonString
        } else {
            allergiesJSON = "[]"
        }
    }
    
    // Helper to update diet type
    func updateDietType(_ dietType: DietType) {
        dietTypeRaw = dietType.rawValue
    }
    
    // Helper to update cuisine preference
    func updateCuisinePreference(_ cuisine: CuisineType) {
        cuisinePreferenceRaw = cuisine.rawValue
    }
    
    // Helper to update appearance mode
    func updateAppearanceMode(_ mode: AppearanceMode) {
        appearanceModeRaw = mode.rawValue
    }

    init(
        id: UUID = UUID(),
        dietType: DietType = .none,
        allergies: [Allergy] = [],
        cuisinePreference: CuisineType = .any,
        calorieMin: Int? = nil,
        calorieMax: Int? = nil,
        appearanceMode: AppearanceMode = .system
    ) {
        self.id = id
        self.dietTypeRaw = dietType.rawValue
        if let encoded = try? JSONEncoder().encode(allergies),
           let jsonString = String(data: encoded, encoding: .utf8) {
            self.allergiesJSON = jsonString
        } else {
            self.allergiesJSON = "[]"
        }
        self.cuisinePreferenceRaw = cuisinePreference.rawValue
        self.calorieMin = calorieMin
        self.calorieMax = calorieMax
        self.appearanceModeRaw = appearanceMode.rawValue
    }
}

enum AppearanceMode: String, Codable, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

enum DietType: String, Codable, CaseIterable {
    case none = "None"
    case keto = "Keto"
    case vegan = "Vegan"
    case vegetarian = "Vegetarian"
    case paleo = "Paleo"
    case glutenFree = "Gluten-Free"
}

enum Allergy: String, Codable, CaseIterable {
    case nuts = "Nuts"
    case dairy = "Dairy"
    case shellfish = "Shellfish"
    case eggs = "Eggs"
    case soy = "Soy"
    case wheat = "Wheat"
}

enum CuisineType: String, Codable, CaseIterable {
    case any = "Any"
    case italian = "Italian"
    case mexican = "Mexican"
    case asian = "Asian"
    case indian = "Indian"
    case mediterranean = "Mediterranean"
    case american = "American"
}
