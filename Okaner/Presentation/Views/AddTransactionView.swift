//
//  AddTransactionView.swift
//  Okaner
//
//  View for adding new transactions
//

import SwiftUI

/// View for adding a new transaction
struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: TransactionViewModel
    @ObservedObject var categoryViewModel: CategoryViewModel
    
    let transactionType: TransactionType
    
    @State private var amount: String = ""
    @State private var description: String = ""
    @State private var isIncome: Bool = false
    @State private var selectedCategory: Category?
    @State private var selectedFrequency: Frequency = .monthly
    @State private var date = Date()
    @State private var showingCategoryPicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Transaction Details") {
                    // Income/Expense Toggle
                    Picker("Type", selection: $isIncome) {
                        Text("Expense").tag(false)
                        Text("Income").tag(true)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    // Amount
                    HStack {
                        Text("¥")
                        TextField("Amount", text: $amount)
                            .keyboardType(.numberPad)
                    }
                    
                    // Description
                    TextField("Description", text: $description)
                    
                    // Date (for on-demand transactions)
                    if transactionType == .onDemand {
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                    }
                    
                    // Frequency (for fixed transactions)
                    if transactionType == .fixed {
                        Picker("Frequency", selection: $selectedFrequency) {
                            ForEach(Frequency.allCases, id: \.self) { frequency in
                                Text(frequency.rawValue).tag(frequency)
                            }
                        }
                    }
                }
                
                Section("Category") {
                    Button(action: { showingCategoryPicker = true }) {
                        HStack {
                            if let category = selectedCategory {
                                Image(systemName: category.iconName)
                                    .foregroundColor(category.color)
                                Text(category.name)
                                    .foregroundColor(.primary)
                            } else {
                                Image(systemName: "tag")
                                    .foregroundColor(.gray)
                                Text("Select Category")
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Add \(transactionType.rawValue) Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTransaction()
                    }
                    .disabled(!isValid)
                }
            }
            .sheet(isPresented: $showingCategoryPicker) {
                CategoryPickerView(
                    categories: categoryViewModel.categories,
                    selectedCategory: $selectedCategory
                )
            }
        }
    }
    
    private var isValid: Bool {
        guard let amountValue = Double(amount), amountValue > 0 else { return false }
        return !description.isEmpty && selectedCategory != nil
    }
    
    private func saveTransaction() {
        guard let amountValue = Double(amount) else { return }
        
        Task {
            await viewModel.addTransaction(
                amount: amountValue,
                description: description,
                date: date,
                isIncome: isIncome,
                type: transactionType,
                frequency: transactionType == .fixed ? selectedFrequency : nil,
                category: selectedCategory
            )
            dismiss()
        }
    }
}
