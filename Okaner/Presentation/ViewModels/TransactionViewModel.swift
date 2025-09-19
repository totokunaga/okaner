//
//  TransactionViewModel.swift
//  Okaner
//
//  ViewModel for managing transaction-related operations
//

import Foundation
import SwiftData
import Combine

/// ViewModel for managing transactions
@MainActor
final class TransactionViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var fixedTransactions: [Transaction] = []
    @Published var onDemandTransactions: [Transaction] = []
    @Published var categories: [Category] = []
    @Published var selectedCategory: Category?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let transactionRepository: TransactionRepositoryProtocol
    private let categoryRepository: CategoryRepositoryProtocol
    
    init(transactionRepository: TransactionRepositoryProtocol, 
         categoryRepository: CategoryRepositoryProtocol) {
        self.transactionRepository = transactionRepository
        self.categoryRepository = categoryRepository
    }
    
    /// Load all transactions
    func loadTransactions() async {
        isLoading = true
        do {
            transactions = try await transactionRepository.fetchAllTransactions()
            fixedTransactions = transactions.filter { $0.transactionType == .fixed }
            onDemandTransactions = transactions.filter { $0.transactionType == .onDemand }
        } catch {
            errorMessage = "Failed to load transactions: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    /// Load transactions for a specific type
    func loadTransactions(type: TransactionType) async {
        isLoading = true
        do {
            let fetchedTransactions = try await transactionRepository.fetchTransactions(type: type)
            if type == .fixed {
                fixedTransactions = fetchedTransactions
            } else {
                onDemandTransactions = fetchedTransactions
            }
        } catch {
            errorMessage = "Failed to load \(type.rawValue) transactions: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    /// Load all categories
    func loadCategories() async {
        do {
            categories = try await categoryRepository.fetchAllCategories()
        } catch {
            errorMessage = "Failed to load categories: \(error.localizedDescription)"
        }
    }
    
    /// Add a new transaction
    func addTransaction(
        amount: Double,
        description: String,
        date: Date,
        isIncome: Bool,
        type: TransactionType,
        frequency: Frequency?,
        category: Category?
    ) async {
        let transaction = Transaction(
            amount: amount,
            description: description,
            date: date,
            isIncome: isIncome,
            transactionType: type,
            frequency: frequency,
            category: category
        )
        
        do {
            try await transactionRepository.addTransaction(transaction)
            await loadTransactions()
        } catch {
            errorMessage = "Failed to add transaction: \(error.localizedDescription)"
        }
    }
    
    /// Update an existing transaction
    func updateTransaction(_ transaction: Transaction) async {
        do {
            try await transactionRepository.updateTransaction(transaction)
            await loadTransactions()
        } catch {
            errorMessage = "Failed to update transaction: \(error.localizedDescription)"
        }
    }
    
    /// Delete a transaction
    func deleteTransaction(_ transaction: Transaction) async {
        do {
            try await transactionRepository.deleteTransaction(transaction)
            await loadTransactions()
        } catch {
            errorMessage = "Failed to delete transaction: \(error.localizedDescription)"
        }
    }
    
    /// Get transactions for a specific date range
    func getTransactions(from startDate: Date, to endDate: Date) async -> [Transaction] {
        do {
            return try await transactionRepository.fetchTransactions(from: startDate, to: endDate)
        } catch {
            errorMessage = "Failed to fetch transactions: \(error.localizedDescription)"
            return []
        }
    }
    
    /// Calculate total income for current month
    func calculateMonthlyIncome() async -> Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        let endOfMonth = calendar.dateInterval(of: .month, for: now)?.end ?? now
        
        do {
            return try await transactionRepository.calculateTotalIncome(from: startOfMonth, to: endOfMonth)
        } catch {
            errorMessage = "Failed to calculate income: \(error.localizedDescription)"
            return 0
        }
    }
    
    /// Calculate total expenses for current month
    func calculateMonthlyExpenses() async -> Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        let endOfMonth = calendar.dateInterval(of: .month, for: now)?.end ?? now
        
        do {
            return try await transactionRepository.calculateTotalExpenses(from: startOfMonth, to: endOfMonth)
        } catch {
            errorMessage = "Failed to calculate expenses: \(error.localizedDescription)"
            return 0
        }
    }
}