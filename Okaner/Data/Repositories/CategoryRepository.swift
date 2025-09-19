//
//  CategoryRepository.swift
//  Okaner
//
//  Concrete implementation of CategoryRepositoryProtocol using SwiftData
//

import Foundation
import SwiftData

/// Concrete implementation of category repository using SwiftData
final class CategoryRepository: CategoryRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllCategories() async throws -> [Category] {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func addCategory(_ category: Category) async throws {
        modelContext.insert(category)
        try modelContext.save()
    }
    
    func updateCategory(_ category: Category) async throws {
        try modelContext.save()
    }
    
    func deleteCategory(_ category: Category) async throws {
        modelContext.delete(category)
        try modelContext.save()
    }
    
    func initializeDefaultCategoriesIfNeeded() async throws {
        let existingCategories = try await fetchAllCategories()
        
        if existingCategories.isEmpty {
            let defaultCategories = Category.defaultCategories()
            for category in defaultCategories {
                modelContext.insert(category)
            }
            try modelContext.save()
        }
    }
}