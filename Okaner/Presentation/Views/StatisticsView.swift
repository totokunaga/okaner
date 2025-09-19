//
//  StatisticsView.swift
//  Okaner
//
//  View for displaying expense statistics and graphs
//

import SwiftUI
import SwiftData
import Charts

/// View for displaying statistics and graphs
struct StatisticsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: StatisticsViewModel
    @State private var selectedTab = 0
    
    init() {
        let context = ModelContext(try! ModelContainer(for: Transaction.self, Category.self, SavingGoal.self))
        let transactionRepo = TransactionRepository(modelContext: context)
        let savingGoalRepo = SavingGoalRepository(modelContext: context)
        
        _viewModel = StateObject(wrappedValue: StatisticsViewModel(
            transactionRepository: transactionRepo,
            savingGoalRepository: savingGoalRepo
        ))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Month selector
                    MonthSelectorView(
                        selectedMonth: $viewModel.selectedMonth,
                        onMonthChange: { offset in
                            viewModel.changeMonth(by: offset)
                        }
                    )
                    
                    // Summary cards
                    HStack(spacing: 15) {
                        SummaryCard(
                            title: "Income",
                            amount: viewModel.monthlyIncome,
                            color: .green,
                            icon: "arrow.down.circle.fill"
                        )
                        
                        SummaryCard(
                            title: "Expenses",
                            amount: viewModel.monthlyExpenses,
                            color: .red,
                            icon: "arrow.up.circle.fill"
                        )
                    }
                    .padding(.horizontal)
                    
                    // Saving goal card
                    if viewModel.savingGoalAmount > 0 {
                        SavingProgressCard(
                            targetAmount: viewModel.savingGoalAmount,
                            currentSaved: max(0, viewModel.monthlyIncome - viewModel.monthlyExpenses),
                            monthlyIncome: viewModel.monthlyIncome
                        )
                        .padding(.horizontal)
                    }
                    
                    // Main graph
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Expense Tracking")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ExpenseGraphView(
                            dailyStatistics: viewModel.dailyStatistics,
                            dailyBudgetLimit: viewModel.dailyBudgetLimit
                        )
                        .frame(height: 250)
                        .padding(.horizontal)
                    }
                    
                    // Legend
                    GraphLegendView()
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Statistics")
            .task {
                await viewModel.loadStatistics()
            }
            .refreshable {
                await viewModel.loadStatistics()
            }
        }
    }
}

/// Month selector component
struct MonthSelectorView: View {
    @Binding var selectedMonth: Date
    let onMonthChange: (Int) -> Void
    
    private var monthFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
    
    var body: some View {
        HStack {
            Button(action: { onMonthChange(-1) }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            Text(monthFormatter.string(from: selectedMonth))
                .font(.headline)
            
            Spacer()
            
            Button(action: { onMonthChange(1) }) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal)
    }
}

/// Summary card component
struct SummaryCard: View {
    let title: String
    let amount: Double
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text("¥\(Int(amount))")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

/// Saving progress card
struct SavingProgressCard: View {
    let targetAmount: Double
    let currentSaved: Double
    let monthlyIncome: Double
    
    private var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(1.0, currentSaved / targetAmount)
    }
    
    private var progressPercentage: Int {
        Int(progress * 100)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "target")
                    .foregroundColor(.blue)
                Text("Saving Goal Progress")
                    .font(.headline)
            }
            
            ProgressView(value: progress) {
                HStack {
                    Text("¥\(Int(currentSaved))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("¥\(Int(targetAmount))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            .tint(progress >= 1.0 ? .green : .blue)
            
            Text("\(progressPercentage)% of goal achieved")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

/// Expense graph view using Charts
struct ExpenseGraphView: View {
    let dailyStatistics: [DailyStatistic]
    let dailyBudgetLimit: Double
    
    var body: some View {
        Chart {
            // Daily expense bars
            ForEach(dailyStatistics) { stat in
                BarMark(
                    x: .value("Day", stat.date.dayOfMonth),
                    y: .value("Expense", stat.dailyExpense)
                )
                .foregroundStyle(Color.blue)
                .opacity(0.7)
            }
            
            // Cumulative expense line
            ForEach(dailyStatistics) { stat in
                LineMark(
                    x: .value("Day", stat.date.dayOfMonth),
                    y: .value("Cumulative", stat.cumulativeExpense)
                )
                .foregroundStyle(Color.red)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            .symbol(.circle)
            .symbolSize(30)
            
            // Daily budget line (straight line)
            ForEach(dailyStatistics) { stat in
                LineMark(
                    x: .value("Day", stat.date.dayOfMonth),
                    y: .value("Budget", stat.dailyBudgetLine)
                )
                .foregroundStyle(Color.gray)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { value in
                AxisGridLine()
                AxisTick()
                AxisValueLabel()
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisGridLine()
                AxisTick()
                AxisValueLabel()
            }
        }
    }
}

/// Graph legend view
struct GraphLegendView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Rectangle()
                    .fill(Color.blue.opacity(0.7))
                    .frame(width: 20, height: 10)
                Text("Daily Expense")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Rectangle()
                    .fill(Color.red)
                    .frame(width: 20, height: 2)
                Text("Cumulative Expense")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 20, height: 1)
                    .overlay(
                        GeometryReader { geometry in
                            Path { path in
                                path.move(to: CGPoint(x: 0, y: geometry.size.height / 2))
                                path.addLine(to: CGPoint(x: geometry.size.width, y: geometry.size.height / 2))
                            }
                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                            .foregroundColor(.gray)
                        }
                    )
                Text("Daily Budget Limit")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// Extension to get day of month
extension Date {
    var dayOfMonth: Int {
        Calendar.current.component(.day, from: self)
    }
}