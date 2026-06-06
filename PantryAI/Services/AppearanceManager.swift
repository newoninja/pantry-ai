import SwiftUI

@Observable
class AppearanceManager {
    static let shared = AppearanceManager()
    
    var colorScheme: ColorScheme? {
        didSet {
            updateAppearance()
        }
    }
    
    private init() {}
    
    func setAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .light:
            colorScheme = .light
        case .dark:
            colorScheme = .dark
        case .system:
            colorScheme = nil // nil means use system setting
        }
        updateAppearance()
    }
    
    private func updateAppearance() {
        // Update window appearance
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.forEach { window in
                window.overrideUserInterfaceStyle = colorScheme == .light ? .light : 
                                                   colorScheme == .dark ? .dark : .unspecified
            }
        }
    }
}
