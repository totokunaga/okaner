# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Okaner is a money expense tracker iOS application built with SwiftUI and SwiftData. The app helps users track their expenses and income, set monthly saving goals, and visualize their spending patterns through statistical graphs.

## Build and Development Commands

### Build the project
```bash
xcodebuild -scheme Okaner -configuration Debug build
```

### Run tests
```bash
# Run unit tests
xcodebuild test -scheme Okaner -destination 'platform=iOS Simulator,name=iPhone 16'

# Run UI tests
xcodebuild test -scheme Okaner -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:OkanerUITests
```

### Clean build folder
```bash
xcodebuild clean -scheme Okaner
```

### Open in Xcode
```bash
open Okaner.xcodeproj
```

## Architecture

The application follows MVVM pattern with Clean Architecture principles:

### Core Components

#### Data Layer (`Okaner/Data/`)
- **Models**: SwiftData models for `Transaction`, `Category`, and `SavingGoal`
- **Repositories**: Concrete implementations of repository protocols using SwiftData

#### Domain Layer (`Okaner/Domain/`)
- **Repositories**: Protocol definitions for data operations (TransactionRepositoryProtocol, CategoryRepositoryProtocol, SavingGoalRepositoryProtocol)

#### Presentation Layer (`Okaner/Presentation/`)
- **ViewModels**: MVVM ViewModels managing business logic and state
  - `TransactionViewModel`: Manages transaction operations
  - `CategoryViewModel`: Handles category management
  - `SavingGoalViewModel`: Controls saving goals
  - `StatisticsViewModel`: Generates statistics and graph data
- **Views**: SwiftUI views organized by feature
  - `MainTabView`: Tab navigation container
  - `FixedTransactionsView`: Fixed/recurring transactions
  - `OnDemandTransactionsView`: One-time transactions
  - `StatisticsView`: Graphs and analytics with Charts framework
  - `TransactionHistoryView`: Complete transaction history

### Key Patterns

1. **Data Persistence**: SwiftData with @Model macros and ModelContainer
2. **Dependency Injection**: Repository protocols injected into ViewModels
3. **State Management**: @StateObject for ViewModels, @Environment for modelContext
4. **Navigation**: TabView-based navigation with four main sections
5. **Testing**: Swift Testing framework with @Test attribute

## Testing Structure

- **OkanerTests/**: Unit tests using Swift Testing framework
- **OkanerUITests/**: UI tests for interface testing

When writing tests, use the Swift Testing framework syntax:
```swift
@Test func testName() async throws {
    #expect(condition)
}
```