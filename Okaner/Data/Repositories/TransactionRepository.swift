//
//  TransactionRepository.swift
//  Okaner
//
//  Concrete implementation of TransactionRepositoryProtocol using SwiftData
//

import Foundation
import SwiftData

/// Concrete implementation of transaction repository using SwiftData
final class TransactionRepository: TransactionRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllTransactions() async throws -> [Transaction] {
        let descriptor = FetchDescriptor<Transaction>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction] {
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate { transaction in
                transaction.date >= startDate && transaction.date <= endDate
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchTransactions(type: TransactionType) async throws -> [Transaction] {
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate { transaction in
                transaction.transactionType == type
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchTransactions(for category: Category) async throws -> [Transaction] {
        // Fetch all transactions and filter in memory due to SwiftData predicate limitations
        let allTransactions = try await fetchAllTransactions()
        return allTransactions.filter { $0.category?.id == category.id }
    }
    
    func addTransaction(_ transaction: Transaction) async throws {
        modelContext.insert(transaction)
        try modelContext.save()
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        transaction.updatedAt = Date()
        try modelContext.save()
    }
    
    func deleteTransaction(_ transaction: Transaction) async throws {
        modelContext.delete(transaction)
        try modelContext.save()
    }
    
    func calculateTotalIncome(from startDate: Date, to endDate: Date) async throws -> Double {
        let transactions = try await fetchTransactions(from: startDate, to: endDate)
        return transactions
            .filter { $0.isIncome }
            .reduce(0) { $0 + $1.amount }
    }
    
    func calculateTotalExpenses(from startDate: Date, to endDate: Date) async throws -> Double {
        let transactions = try await fetchTransactions(from: startDate, to: endDate)
        return transactions
            .filter { !$0.isIncome }
            .reduce(0) { $0 + $1.amount }
    }
}