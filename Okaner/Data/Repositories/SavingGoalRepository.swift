//
//  SavingGoalRepository.swift
//  Okaner
//
//  Concrete implementation of SavingGoalRepositoryProtocol using SwiftData
//

import Foundation
import SwiftData

/// Concrete implementation of saving goal repository using SwiftData
final class SavingGoalRepository: SavingGoalRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchSavingGoal(for month: Date) async throws -> SavingGoal? {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: month)
        guard let startOfMonth = calendar.date(from: components),
              let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
            return nil
        }
        
        let descriptor = FetchDescriptor<SavingGoal>(
            predicate: #Predicate { goal in
                goal.month >= startOfMonth && goal.month <= endOfMonth
            }
        )
        
        let goals = try modelContext.fetch(descriptor)
        return goals.first
    }
    
    func fetchAllSavingGoals() async throws -> [SavingGoal] {
        let descriptor = FetchDescriptor<SavingGoal>(
            sortBy: [SortDescriptor(\.month, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func saveSavingGoal(_ savingGoal: SavingGoal) async throws {
        // Check if goal already exists for this month
        if let existingGoal = try await fetchSavingGoal(for: savingGoal.month) {
            existingGoal.targetAmount = savingGoal.targetAmount
            existingGoal.updatedAt = Date()
        } else {
            modelContext.insert(savingGoal)
        }
        try modelContext.save()
    }
    
    func deleteSavingGoal(_ savingGoal: SavingGoal) async throws {
        modelContext.delete(savingGoal)
        try modelContext.save()
    }
}