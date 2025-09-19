//
//  CategoryViewModel.swift
//  Okaner
//
//  ViewModel for managing category-related operations
//

import Foundation
import SwiftUI

/// ViewModel for managing categories
@MainActor
final class CategoryViewModel: ObservableObject {
    @Published var categories: [Category] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let categoryRepository: CategoryRepositoryProtocol
    
    init(categoryRepository: CategoryRepositoryProtocol) {
        self.categoryRepository = categoryRepository
    }
    
    /// Load all categories
    func loadCategories() async {
        isLoading = true
        do {
            categories = try await categoryRepository.fetchAllCategories()
        } catch {
            errorMessage = "Failed to load categories: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    /// Initialize default categories if needed
    func initializeDefaultCategories() async {
        do {
            try await categoryRepository.initializeDefaultCategoriesIfNeeded()
            await loadCategories()
        } catch {
            errorMessage = "Failed to initialize default categories: \(error.localizedDescription)"
        }
    }
    
    /// Add a new category
    func addCategory(name: String, iconName: String, colorHex: String) async {
        let category = Category(
            name: name,
            iconName: iconName,
            colorHex: colorHex,
            isPredefined: false
        )
        
        do {
            try await categoryRepository.addCategory(category)
            await loadCategories()
        } catch {
            errorMessage = "Failed to add category: \(error.localizedDescription)"
        }
    }
    
    /// Update an existing category
    func updateCategory(_ category: Category) async {
        do {
            try await categoryRepository.updateCategory(category)
            await loadCategories()
        } catch {
            errorMessage = "Failed to update category: \(error.localizedDescription)"
        }
    }
    
    /// Delete a category
    func deleteCategory(_ category: Category) async {
        do {
            try await categoryRepository.deleteCategory(category)
            await loadCategories()
        } catch {
            errorMessage = "Failed to delete category: \(error.localizedDescription)"
        }
    }
}