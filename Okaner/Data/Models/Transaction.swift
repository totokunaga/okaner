//
//  Transaction.swift
//  Okaner
//
//  Data model for representing financial transactions (both expenses and income)
//

import Foundation
import SwiftData

/// Represents a financial transaction in the app
/// Can be either an expense or income, fixed or on-demand
@Model
final class Transaction {
    /// Unique identifier for the transaction
    var id: UUID
    
    /// Amount of the transaction in the user's currency
    var amount: Double
    
    /// Description of what the transaction is for
    var transactionDescription: String
    
    /// Date when the transaction occurred
    var date: Date
    
    /// Whether this is an expense (false) or income (true)
    var isIncome: Bool
    
    /// Type of transaction
    var transactionType: TransactionType
    
    /// Frequency for fixed transactions
    var frequency: Frequency?
    
    /// Reference to the category this transaction belongs to
    var category: Category?
    
    /// Date when the transaction was created in the app
    var createdAt: Date
    
    /// Date when the transaction was last modified
    var updatedAt: Date
    
    init(
        amount: Double,
        description: String,
        date: Date = Date(),
        isIncome: Bool,
        transactionType: TransactionType,
        frequency: Frequency? = nil,
        category: Category? = nil
    ) {
        self.id = UUID()
        self.amount = amount
        self.transactionDescription = description
        self.date = date
        self.isIncome = isIncome
        self.transactionType = transactionType
        self.frequency = frequency
        self.category = category
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

/// Enum representing the type of transaction
enum TransactionType: String, Codable, CaseIterable {
    case fixed = "Fixed"
    case onDemand = "On-Demand"
}

/// Enum representing the frequency of fixed transactions
enum Frequency: String, Codable, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
}