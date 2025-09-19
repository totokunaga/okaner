//
//  SavingGoalViewModel.swift
//  Okaner
//
//  ViewModel for managing saving goal operations
//

import Foundation

/// ViewModel for managing saving goals
@MainActor
final class SavingGoalViewModel: ObservableObject {
    @Published var currentMonthGoal: SavingGoal?
    @Published var allGoals: [SavingGoal] = []
    @Published var dailySpendingLimit: Double = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let savingGoalRepository: SavingGoalRepositoryProtocol
    private let transactionRepository: TransactionRepositoryProtocol
    
    init(savingGoalRepository: SavingGoalRepositoryProtocol,
         transactionRepository: TransactionRepositoryProtocol) {
        self.savingGoalRepository = savingGoalRepository
        self.transactionRepository = transactionRepository
    }
    
    /// Load the current month's saving goal
    func loadCurrentMonthGoal() async {
        isLoading = true
        do {
            currentMonthGoal = try await savingGoalRepository.fetchSavingGoal(for: Date())
            if let goal = currentMonthGoal {
                await calculateDailySpendingLimit(goal: goal)
            }
        } catch {
            errorMessage = "Failed to load saving goal: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    /// Load all saving goals
    func loadAllGoals() async {
        do {
            allGoals = try await savingGoalRepository.fetchAllSavingGoals()
        } catch {
            errorMessage = "Failed to load saving goals: \(error.localizedDescription)"
        }
    }
    
    /// Set or update the saving goal for the current month
    func setSavingGoal(amount: Double) async {
        let goal = SavingGoal(targetAmount: amount, month: SavingGoal.currentMonthGoal())
        
        do {
            try await savingGoalRepository.saveSavingGoal(goal)
            await loadCurrentMonthGoal()
        } catch {
            errorMessage = "Failed to save saving goal: \(error.localizedDescription)"
        }
    }
    
    /// Delete a saving goal
    func deleteSavingGoal(_ goal: SavingGoal) async {
        do {
            try await savingGoalRepository.deleteSavingGoal(goal)
            await loadCurrentMonthGoal()
        } catch {
            errorMessage = "Failed to delete saving goal: \(error.localizedDescription)"
        }
    }
    
    /// Calculate daily spending limit based on saving goal and income
    private func calculateDailySpendingLimit(goal: SavingGoal) async {
        let calendar = Calendar.current
        let now = Date()
        guard let monthInterval = calendar.dateInterval(of: .month, for: now) else { return }
        
        let startOfMonth = monthInterval.start
        let endOfMonth = monthInterval.end
        let daysInMonth = calendar.dateComponents([.day], from: startOfMonth, to: endOfMonth).day ?? 30
        
        do {
            let monthlyIncome = try await transactionRepository.calculateTotalIncome(
                from: startOfMonth,
                to: endOfMonth
            )
            
            let availableToSpend = monthlyIncome - goal.targetAmount
            dailySpendingLimit = max(0, availableToSpend / Double(daysInMonth))
        } catch {
            errorMessage = "Failed to calculate daily spending limit: \(error.localizedDescription)"
            dailySpendingLimit = 0
        }
    }
    
    /// Get remaining budget for the current month
    func getRemainingBudget() async -> Double {
        guard let goal = currentMonthGoal else { return 0 }
        
        let calendar = Calendar.current
        let now = Date()
        guard let monthInterval = calendar.dateInterval(of: .month, for: now) else { return 0 }
        
        do {
            let monthlyIncome = try await transactionRepository.calculateTotalIncome(
                from: monthInterval.start,
                to: monthInterval.end
            )
            let monthlyExpenses = try await transactionRepository.calculateTotalExpenses(
                from: monthInterval.start,
                to: monthInterval.end
            )
            
            return monthlyIncome - monthlyExpenses - goal.targetAmount
        } catch {
            return 0
        }
    }
}