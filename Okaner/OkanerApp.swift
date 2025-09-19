//
//  OkanerApp.swift
//  Okaner
//
//  Created by Tomoya Tokunaga (Woven by Toyota, Inc.)/朋也 徳永 on 2025/09/15.
//

import SwiftUI
import SwiftData

@main
struct OkanerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Transaction.self,
            Category.self,
            SavingGoal.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .onAppear {
                    // Initialize default categories on first launch
                    Task { @MainActor in
                        let context = sharedModelContainer.mainContext
                        let categoryRepo = CategoryRepository(modelContext: context)
                        try? await categoryRepo.initializeDefaultCategoriesIfNeeded()
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
