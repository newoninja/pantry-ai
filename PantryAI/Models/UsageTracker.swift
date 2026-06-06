import Foundation
import SwiftData

@Model
final class UsageTracker {
    var generationsThisMonth: Int
    var lastResetDate: Date

    static let freeMonthlyLimit = 10

    init() {
        self.generationsThisMonth = 0
        self.lastResetDate = Date()
    }

    var needsMonthlyReset: Bool {
        let calendar = Calendar.current
        let now = Date()
        
        // Compare year and month to handle year boundaries correctly
        let nowComponents = calendar.dateComponents([.year, .month], from: now)
        let lastResetComponents = calendar.dateComponents([.year, .month], from: lastResetDate)
        
        return nowComponents.year != lastResetComponents.year || 
               nowComponents.month != lastResetComponents.month
    }

    func resetIfNeeded() {
        if needsMonthlyReset {
            generationsThisMonth = 0
            lastResetDate = Date()
        }
    }

    func incrementUsage() {
        resetIfNeeded()
        generationsThisMonth += 1
    }

    func canGenerate(isSubscribed: Bool) -> Bool {
        resetIfNeeded()
        return isSubscribed || generationsThisMonth < Self.freeMonthlyLimit
    }

    var remainingFreeGenerations: Int {
        resetIfNeeded()
        return max(0, Self.freeMonthlyLimit - generationsThisMonth)
    }
}
