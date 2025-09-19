//
//  SavingGoalRepositoryProtocol.swift
//  Okaner
//
//  Protocol defining saving goal repository operations
//

import Foundation

/// Protocol for saving goal repository operations
protocol SavingGoalRepositoryProtocol {
    /// Fetch the saving goal for a specific month
    func fetchSavingGoal(for month: Date) async throws -> SavingGoal?
    
    /// Fetch all saving goals
    func fetchAllSavingGoals() async throws -> [SavingGoal]
    
    /// Add or update a saving goal
    func saveSavingGoal(_ savingGoal: SavingGoal) async throws
    
    /// Delete a saving goal
    func deleteSavingGoal(_ savingGoal: SavingGoal) async throws
}