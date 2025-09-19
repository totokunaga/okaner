//
//  TransactionHistoryView.swift
//  Okaner
//
//  View for displaying the history of all transactions
//

import SwiftUI
import SwiftData

/// View for displaying transaction history
struct TransactionHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: TransactionViewModel
    @StateObject private var categoryViewModel: CategoryViewModel
    @State private var searchText = ""
    @State private var selectedFilter: FilterOption = .all
    @State private var selectedCategory: Category?
    @State private var showingFilterSheet = false
    
    enum FilterOption: String, CaseIterable {
        case all = "All"
        case income = "Income"
        case expense = "Expense"
        case fixed = "Fixed"
        case onDemand = "On-Demand"
    }
    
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
                // Filter bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(FilterOption.allCases, id: \.self) { option in
                            FilterChip(
                                title: option.rawValue,
                                isSelected: selectedFilter == option,
                                action: { selectedFilter = option }
                            )
                        }
                        
                        if let category = selectedCategory {
                            FilterChip(
                                title: category.name,
                                isSelected: true,
                                icon: category.iconName,
                                color: category.color,
                                showClose: true,
                                action: { selectedCategory = nil }
                            )
                        }
                        
                        Button(action: { showingFilterSheet = true }) {
                            Label("Category", systemImage: "line.3.horizontal.decrease.circle")
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(.systemGray5))
                                .cornerRadius(15)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 5)
                
                // Transactions list grouped by date
                List {
                    ForEach(groupedTransactions.keys.sorted(by: >), id: \.self) { date in
                        Section(header: Text(dateFormatter.string(from: date))) {
                            ForEach(groupedTransactions[date] ?? []) { transaction in
                                TransactionHistoryRow(transaction: transaction)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            Task {
                                                await viewModel.deleteTransaction(transaction)
                                            }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Search transactions")
            }
            .navigationTitle("History")
            .sheet(isPresented: $showingFilterSheet) {
                CategoryFilterSheet(
                    categories: categoryViewModel.categories,
                    selectedCategory: $selectedCategory
                )
            }
            .task {
                await viewModel.loadTransactions()
                await categoryViewModel.loadCategories()
            }
            .refreshable {
                await viewModel.loadTransactions()
            }
        }
    }
    
    private var filteredTransactions: [Transaction] {
        var transactions = viewModel.transactions
        
        // Apply text search
        if !searchText.isEmpty {
            transactions = transactions.filter {
                $0.transactionDescription.localizedCaseInsensitiveContains(searchText) ||
                ($0.category?.name.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // Apply filter
        switch selectedFilter {
        case .all:
            break
        case .income:
            transactions = transactions.filter { $0.isIncome }
        case .expense:
            transactions = transactions.filter { !$0.isIncome }
        case .fixed:
            transactions = transactions.filter { $0.transactionType == .fixed }
        case .onDemand:
            transactions = transactions.filter { $0.transactionType == .onDemand }
        }
        
        // Apply category filter
        if let category = selectedCategory {
            transactions = transactions.filter { $0.category?.id == category.id }
        }
        
        return transactions
    }
    
    private var groupedTransactions: [Date: [Transaction]] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredTransactions) { transaction in
            calendar.startOfDay(for: transaction.date)
        }
        return grouped
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }
}

/// Filter chip component
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    var icon: String? = nil
    var color: Color = .blue
    var showClose: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                Text(title)
                    .font(.caption)
                if showClose {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? color : Color(.systemGray5))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(15)
        }
    }
}

/// Transaction history row
struct TransactionHistoryRow: View {
    let transaction: Transaction
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
    
    var body: some View {
        HStack {
            // Category icon
            if let category = transaction.category {
                Image(systemName: category.iconName)
                    .foregroundColor(category.color)
                    .frame(width: 35)
            } else {
                Image(systemName: "tag")
                    .foregroundColor(.gray)
                    .frame(width: 35)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.transactionDescription)
                    .font(.body)
                    .lineLimit(1)
                
                HStack(spacing: 5) {
                    Text(timeFormatter.string(from: transaction.date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let category = transaction.category {
                        Text("• \(category.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if transaction.transactionType == .fixed,
                       let frequency = transaction.frequency {
                        Text("• \(frequency.rawValue)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(transaction.isIncome ? "+¥\(Int(transaction.amount))" : "-¥\(Int(transaction.amount))")
                    .font(.headline)
                    .foregroundColor(transaction.isIncome ? .green : .red)
                
                Image(systemName: transaction.transactionType == .fixed ? "repeat" : "1.circle")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

/// Category filter sheet
struct CategoryFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    let categories: [Category]
    @Binding var selectedCategory: Category?
    
    var body: some View {
        NavigationStack {
            List(categories) { category in
                Button(action: {
                    selectedCategory = category
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: category.iconName)
                            .foregroundColor(category.color)
                            .frame(width: 30)
                        
                        Text(category.name)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if selectedCategory?.id == category.id {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Filter by Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if selectedCategory != nil {
                        Button("Clear") {
                            selectedCategory = nil
                            dismiss()
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}