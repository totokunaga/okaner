//
//  TransactionRepositoryProtocol.swift
//  Okaner
//
//  Protocol defining transaction repository operations
//

import Foundation

/// Protocol for transaction repository operations
protocol TransactionRepositoryProtocol {
    /// Fetch all transactions
    func fetchAllTransactions() async throws -> [Transaction]
    
    /// Fetch transactions for a specific date range
    func fetchTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction]
    
    /// Fetch transactions by type
    func fetchTransactions(type: TransactionType) async throws -> [Transaction]
    
    /// Fetch transactions by category
    func fetchTransactions(for category: Category) async throws -> [Transaction]
    
    /// Add a new transaction
    func addTransaction(_ transaction: Transaction) async throws
    
    /// Update an existing transaction
    func updateTransaction(_ transaction: Transaction) async throws
    
    /// Delete a transaction
    func deleteTransaction(_ transaction: Transaction) async throws
    
    /// Calculate total income for a date range
    func calculateTotalIncome(from startDate: Date, to endDate: Date) async throws -> Double
    
    /// Calculate total expenses for a date range
    func calculateTotalExpenses(from startDate: Date, to endDate: Date) async throws -> Double
}