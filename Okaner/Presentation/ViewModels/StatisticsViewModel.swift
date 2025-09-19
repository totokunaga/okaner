//
//  StatisticsViewModel.swift
//  Okaner
//
//  ViewModel for managing statistics and graph data
//

import Foundation
import SwiftUI

/// Data point for the statistics graph
struct DailyStatistic: Identifiable {
    let id = UUID()
    let date: Date
    let dailyExpense: Double
    let cumulativeExpense: Double
    let dailyBudgetLine: Double
}

/// ViewModel for statistics and graphs
@MainActor
final class StatisticsViewModel: ObservableObject {
    @Published var dailyStatistics: [DailyStatistic] = []
    @Published var monthlyIncome: Double = 0
    @Published var monthlyExpenses: Double = 0
    @Published var savingGoalAmount: Double = 0
    @Published var dailyBudgetLimit: Double = 0
    @Published var selectedMonth: Date = Date()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let transactionRepository: TransactionRepositoryProtocol
    private let savingGoalRepository: SavingGoalRepositoryProtocol
    
    init(transactionRepository: TransactionRepositoryProtocol,
         savingGoalRepository: SavingGoalRepositoryProtocol) {
        self.transactionRepository = transactionRepository
        self.savingGoalRepository = savingGoalRepository
    }
    
    /// Load statistics for the selected month
    func loadStatistics() async {
        isLoading = true
        
        let calendar = Calendar.current
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedMonth) else {
            isLoading = false
            return
        }
        
        do {
            // Get saving goal
            if let goal = try await savingGoalRepository.fetchSavingGoal(for: selectedMonth) {
                savingGoalAmount = goal.targetAmount
            } else {
                savingGoalAmount = 0
            }
            
            // Calculate monthly totals
            monthlyIncome = try await transactionRepository.calculateTotalIncome(
                from: monthInterval.start,
                to: monthInterval.end
            )
            monthlyExpenses = try await transactionRepository.calculateTotalExpenses(
                from: monthInterval.start,
                to: monthInterval.end
            )
            
            // Calculate daily budget limit
            let daysInMonth = calendar.range(of: .day, in: .month, for: selectedMonth)?.count ?? 30
            let availableToSpend = max(0, monthlyIncome - savingGoalAmount)
            dailyBudgetLimit = availableToSpend / Double(daysInMonth)
            
            // Generate daily statistics
            await generateDailyStatistics(monthInterval: monthInterval)
            
        } catch {
            errorMessage = "Failed to load statistics: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Generate daily statistics for the graph
    private func generateDailyStatistics(monthInterval: DateInterval) async {
        let calendar = Calendar.current
        var statistics: [DailyStatistic] = []
        var cumulativeExpense: Double = 0
        
        // Get all transactions for the month
        do {
            let transactions = try await transactionRepository.fetchTransactions(
                from: monthInterval.start,
                to: monthInterval.end
            )
            
            // Group transactions by day
            let groupedTransactions = Dictionary(grouping: transactions) { transaction in
                calendar.startOfDay(for: transaction.date)
            }
            
            // Generate statistics for each day
            let daysInMonth = calendar.range(of: .day, in: .month, for: selectedMonth)?.count ?? 30
            
            for dayOffset in 0..<daysInMonth {
                guard let date = calendar.date(byAdding: .day, value: dayOffset, to: monthInterval.start) else {
                    continue
                }
                
                let dayStart = calendar.startOfDay(for: date)
                let dayTransactions = groupedTransactions[dayStart] ?? []
                
                // Calculate daily expense
                let dailyExpense = dayTransactions
                    .filter { !$0.isIncome }
                    .reduce(0) { $0 + $1.amount }
                
                cumulativeExpense += dailyExpense
                
                let statistic = DailyStatistic(
                    date: date,
                    dailyExpense: dailyExpense,
                    cumulativeExpense: cumulativeExpense,
                    dailyBudgetLine: dailyBudgetLimit * Double(dayOffset + 1)
                )
                
                statistics.append(statistic)
            }
            
            dailyStatistics = statistics
            
        } catch {
            errorMessage = "Failed to generate statistics: \(error.localizedDescription)"
        }
    }
    
    /// Change the selected month
    func changeMonth(by value: Int) {
        let calendar = Calendar.current
        if let newMonth = calendar.date(byAdding: .month, value: value, to: selectedMonth) {
            selectedMonth = newMonth
            Task {
                await loadStatistics()
            }
        }
    }
}