//
//  Category.swift
//  Okaner
//
//  Data model for transaction categories
//

import Foundation
import SwiftData
import SwiftUI

/// Represents a category for organizing transactions
@Model
final class Category {
    /// Unique identifier for the category
    var id: UUID
    
    /// Name of the category
    var name: String
    
    /// Icon symbol name for the category (SF Symbol)
    var iconName: String
    
    /// Color for the category (stored as hex string)
    var colorHex: String
    
    /// Whether this is a system-predefined category
    var isPredefined: Bool
    
    /// Transactions associated with this category
    @Relationship(deleteRule: .nullify, inverse: \Transaction.category)
    var transactions: [Transaction]?
    
    /// Date when the category was created
    var createdAt: Date
    
    init(
        name: String,
        iconName: String = "tag.fill",
        colorHex: String = "#007AFF",
        isPredefined: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.isPredefined = isPredefined
        self.createdAt = Date()
    }
    
    /// Computed property to get SwiftUI Color from hex string
    var color: Color {
        Color(hex: colorHex) ?? .blue
    }
    
    /// Default predefined categories
    static func defaultCategories() -> [Category] {
        return [
            Category(name: "Transportation", iconName: "car.fill", colorHex: "#FF9500", isPredefined: true),
            Category(name: "Eat Out", iconName: "fork.knife", colorHex: "#FF3B30", isPredefined: true),
            Category(name: "Grocery", iconName: "cart.fill", colorHex: "#4CD964", isPredefined: true),
            Category(name: "Medical", iconName: "heart.fill", colorHex: "#FF2D55", isPredefined: true),
            Category(name: "Friends", iconName: "person.2.fill", colorHex: "#5856D6", isPredefined: true),
            Category(name: "Beauty", iconName: "sparkles", colorHex: "#FF6482", isPredefined: true),
            Category(name: "Shopping", iconName: "bag.fill", colorHex: "#007AFF", isPredefined: true),
            Category(name: "Learning", iconName: "book.fill", colorHex: "#5AC8FA", isPredefined: true)
        ]
    }
}