//
//  FixedTransactionsView.swift
//  Okaner
//
//  View for managing fixed (recurring) transactions
//

import SwiftUI
import SwiftData

/// View for displaying and managing fixed transactions
struct FixedTransactionsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: TransactionViewModel
    @StateObject private var categoryViewModel: CategoryViewModel
    @State private var showingAddTransaction = false
    @State private var showingSavingGoal = false
    @State private var searchText = ""
    
    init() {
        let context = ModelContext(try! ModelContainer(for: Transaction.self, Category.self, SavingGoal.self))
        let transactionRepo = TransactionRepository(modelContext: context)
        let categoryRepo = CategoryRepository(modelContext: context)
        
        _viewModel = StateObject(wrappedValue: TransactionViewModel(
            transactionRepository: transactionRepo,
            categoryRepository: categoryRepo
        ))
        _categoryViewModel = StateObject(wrappedValue: CategoryViewModel(
            categoryRepository: categoryRepo
        ))
    }
    
    var body: some View {
        NavigationStack {
            List {
                // Income Section
                Section("Fixed Income") {
                    ForEach(filteredIncomeTransactions) { transaction in
                        TransactionRowView(transaction: transaction) {
                            Task {
                                await viewModel.deleteTransaction(transaction)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        deleteTransactions(at: indexSet, from: filteredIncomeTransactions)
                    }
                }
                
                // Expense Section
                Section("Fixed Expenses") {
                    ForEach(filteredExpenseTransactions) { transaction in
                        TransactionRowView(transaction: transaction) {
                            Task {
                                await viewModel.deleteTransaction(transaction)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        deleteTransactions(at: indexSet, from: filteredExpenseTransactions)
                    }
                }
            }
            .navigationTitle("Fixed Transactions")
            .searchable(text: $searchText, prompt: "Search transactions")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingSavingGoal = true }) {
                        Image(systemName: "target")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTransaction = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTransaction) {
                AddTransactionView(
                    viewModel: viewModel,
                    categoryViewModel: categoryViewModel,
                    transactionType: .fixed
                )
            }
            .sheet(isPresented: $showingSavingGoal) {
                SavingGoalView()
            }
            .task {
                await viewModel.loadTransactions(type: .fixed)
                await categoryViewModel.loadCategories()
            }
            .refreshable {
                await viewModel.loadTransactions(type: .fixed)
            }
        }
    }
    
    private var filteredIncomeTransactions: [Transaction] {
        viewModel.fixedTransactions
            .filter { $0.isIncome }
            .filter { searchText.isEmpty || $0.transactionDescription.localizedCaseInsensitiveContains(searchText) }
    }
    
    private var filteredExpenseTransactions: [Transaction] {
        viewModel.fixedTransactions
            .filter { !$0.isIncome }
            .filter { searchText.isEmpty || $0.transactionDescription.localizedCaseInsensitiveContains(searchText) }
    }
    
    private func deleteTransactions(at offsets: IndexSet, from transactions: [Transaction]) {
        for index in offsets {
            let transaction = transactions[index]
            Task {
                await viewModel.deleteTransaction(transaction)
            }
        }
    }
}

/// Row view for displaying a single transaction
struct TransactionRowView: View {
    let transaction: Transaction
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            // Category icon
            if let category = transaction.category {
                Image(systemName: category.iconName)
                    .foregroundColor(category.color)
                    .frame(width: 30)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.transactionDescription)
                    .font(.headline)
                    .lineLimit(1)
                
                HStack {
                    if let category = transaction.category {
                        Text(category.name)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let frequency = transaction.frequency {
                        Text("• \(frequency.rawValue)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Text(transaction.isIncome ? "+¥\(Int(transaction.amount))" : "-¥\(Int(transaction.amount))")
                .font(.headline)
                .foregroundColor(transaction.isIncome ? .green : .red)
        }
        .padding(.vertical, 4)
    }
}
