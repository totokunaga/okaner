//
//  SavingGoalView.swift
//  Okaner
//
//  View for managing monthly saving goals
//

import SwiftUI
import SwiftData

/// View for setting and managing saving goals
struct SavingGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: SavingGoalViewModel
    @State private var goalAmount: String = ""
    @State private var isEditing = false
    
    init() {
        let context = ModelContext(try! ModelContainer(for: Transaction.self, Category.self, SavingGoal.self))
        let savingGoalRepo = SavingGoalRepository(modelContext: context)
        let transactionRepo = TransactionRepository(modelContext: context)
        
        _viewModel = StateObject(wrappedValue: SavingGoalViewModel(
            savingGoalRepository: savingGoalRepo,
            transactionRepository: transactionRepo
        ))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Current Goal Display
                if let currentGoal = viewModel.currentMonthGoal {
                    VStack(spacing: 10) {
                        Text("Current Month's Saving Goal")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("¥\(Int(currentGoal.targetAmount))")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                        
                        Text("Daily spending limit: ¥\(Int(viewModel.dailySpendingLimit))")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Button(action: { isEditing = true }) {
                            Label("Edit Goal", systemImage: "pencil")
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)
                    .padding(.horizontal)
                } else {
                    // No Goal Set
                    VStack(spacing: 10) {
                        Image(systemName: "target")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        
                        Text("No saving goal set")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Set a monthly saving goal to track your progress")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button(action: { isEditing = true }) {
                            Label("Set Goal", systemImage: "plus")
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                }
                
                Spacer()
            }
            .navigationTitle("Saving Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $isEditing) {
                EditSavingGoalView(viewModel: viewModel, currentGoal: viewModel.currentMonthGoal)
            }
            .task {
                await viewModel.loadCurrentMonthGoal()
            }
        }
    }
}

/// View for editing the saving goal
struct EditSavingGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SavingGoalViewModel
    let currentGoal: SavingGoal?
    
    @State private var goalAmount: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Monthly Saving Goal") {
                    HStack {
                        Text("¥")
                        TextField("Amount", text: $goalAmount)
                            .keyboardType(.numberPad)
                    }
                }
                
                Section {
                    Text("Enter the amount you want to save this month")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle(currentGoal != nil ? "Edit Goal" : "Set Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveGoal()
                    }
                    .disabled(Double(goalAmount) == nil || Double(goalAmount) == 0)
                }
            }
            .onAppear {
                if let goal = currentGoal {
                    goalAmount = String(Int(goal.targetAmount))
                }
            }
        }
    }
    
    private func saveGoal() {
        guard let amount = Double(goalAmount), amount > 0 else { return }
        
        Task {
            await viewModel.setSavingGoal(amount: amount)
            dismiss()
        }
    }
}