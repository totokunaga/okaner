//
//  MainTabView.swift
//  Okaner
//
//  Main tab navigation view for the app
//

import SwiftUI
import SwiftData

/// Main tab view containing all navigation tabs
struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            FixedTransactionsView()
                .tabItem {
                    Label("Fixed", systemImage: "calendar.circle.fill")
                }
                .tag(0)
            
            OnDemandTransactionsView()
                .tabItem {
                    Label("On-Demand", systemImage: "plus.circle.fill")
                }
                .tag(1)
            
            StatisticsView()
                .tabItem {
                    Label("Statistics", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            TransactionHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(3)
        }
        .tint(.blue)
    }
}