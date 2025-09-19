//
//  CategoryRepositoryProtocol.swift
//  Okaner
//
//  Protocol defining category repository operations
//

import Foundation

/// Protocol for category repository operations
protocol CategoryRepositoryProtocol {
    /// Fetch all categories
    func fetchAllCategories() async throws -> [Category]
    
    /// Add a new category
    func addCategory(_ category: Category) async throws
    
    /// Update an existing category
    func updateCategory(_ category: Category) async throws
    
    /// Delete a category
    func deleteCategory(_ category: Category) async throws
    
    /// Initialize default categories if needed
    func initializeDefaultCategoriesIfNeeded() async throws
}