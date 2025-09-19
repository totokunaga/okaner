//
//  OnDemandTransactionsView.swift
//  Okaner
//
//  View for managing on-demand (one-time) transactions
//

import SwiftUI
import SwiftData

/// View for displaying and managing on-demand transactions
struct OnDemandTransactionsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: TransactionViewModel
    @StateObject private var categoryViewModel: CategoryViewModel
    @State private var showingAddTransaction = false
    @State private var selectedDate = Date()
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
            VStack {
                // Date selector
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .padding(.horizontal)
                
                List {
                    // Today's transactions
                    if !todayTransactions.isEmpty {
                        Section("Today") {
                            ForEach(todayTransactions) { transaction in
                                TransactionRowView(transaction: transaction) {
                                    Task {
                                        await viewModel.deleteTransaction(transaction)
                                    }
                                }
                            }
                            .onDelete { indexSet in
                                deleteTransactions(at: indexSet, from: todayTransactions)
                            }
                        }
                    }
                    
                    // Selected date transactions
                    Section(dateHeader) {
                        if filteredTransactions.isEmpty {
                            Text("No transactions for this date")
                                .foregroundColor(.secondary)
                                .italic()
                        } else {
                            ForEach(filteredTransactions) { transaction in
                                TransactionRowView(transaction: transaction) {
                                    Task {
                                        await viewModel.deleteTransaction(transaction)
                                    }
                                }
                            }
                            .onDelete { indexSet in
                                deleteTransactions(at: indexSet, from: filteredTransactions)
                            }
                        }
                    }
                    
                    // Summary section
                    Section("Summary") {
                        HStack {
                            Text("Total Income")
                            Spacer()
                            Text("+¥\(totalIncome)")
                                .foregroundColor(.green)
                                .fontWeight(.medium)
                        }
                        
                        HStack {
                            Text("Total Expenses")
                            Spacer()
                            Text("-¥\(totalExpenses)")
                                .foregroundColor(.red)
                                .fontWeight(.medium)
                        }
                        
                        HStack {
                            Text("Net")
                            Spacer()
                            Text("¥\(totalIncome - totalExpenses)")
                                .foregroundColor(totalIncome > totalExpenses ? .green : .red)
                                .fontWeight(.bold)
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Search transactions")
            }
            .navigationTitle("On-Demand")
            .toolbar {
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
                    transactionType: .onDemand
                )
            }
            .task {
                await viewModel.loadTransactions(type: .onDemand)
                await categoryViewModel.loadCategories()
            }
            .refreshable {
                await viewModel.loadTransactions(type: .onDemand)
            }
            .onChange(of: selectedDate) { _, _ in
                Task {
                    await viewModel.loadTransactions(type: .onDemand)
                }
            }
        }
    }
    
    private var dateHeader: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: selectedDate)
    }
    
    private var todayTransactions: [Transaction] {
        let calendar = Calendar.current
        return viewModel.onDemandTransactions
            .filter { calendar.isDateInToday($0.date) }
            .filter { searchText.isEmpty || $0.transactionDescription.localizedCaseInsensitiveContains(searchText) }
    }
    
    private var filteredTransactions: [Transaction] {
        let calendar = Calendar.current
        return viewModel.onDemandTransactions
            .filter { calendar.isDate($0.date, inSameDayAs: selectedDate) && !calendar.isDateInToday($0.date) }
            .filter { searchText.isEmpty || $0.transactionDescription.localizedCaseInsensitiveContains(searchText) }
    }
    
    private var totalIncome: Int {
        let allDayTransactions = viewModel.onDemandTransactions.filter {
            Calendar.current.isDate($0.date, inSameDayAs: selectedDate)
        }
        return Int(allDayTransactions.filter { $0.isIncome }.reduce(0) { $0 + $1.amount })
    }
    
    private var totalExpenses: Int {
        let allDayTransactions = viewModel.onDemandTransactions.filter {
            Calendar.current.isDate($0.date, inSameDayAs: selectedDate)
        }
        return Int(allDayTransactions.filter { !$0.isIncome }.reduce(0) { $0 + $1.amount })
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