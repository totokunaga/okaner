//
//  SavingGoal.swift
//  Okaner
//
//  Data model for monthly saving goals
//

import Foundation
import SwiftData

/// Represents a monthly saving goal
@Model
final class SavingGoal {
    /// Unique identifier for the saving goal
    var id: UUID
    
    /// Target amount to save for the month
    var targetAmount: Double
    
    /// Month and year for this saving goal
    var month: Date
    
    /// Date when the goal was created
    var createdAt: Date
    
    /// Date when the goal was last modified
    var updatedAt: Date
    
    init(targetAmount: Double, month: Date = Date()) {
        self.id = UUID()
        self.targetAmount = targetAmount
        self.month = month
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    /// Get the saving goal for a specific month
    static func currentMonthGoal() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: Date())
        return calendar.date(from: components) ?? Date()
    }
}