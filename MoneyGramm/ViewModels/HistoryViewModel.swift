//
//  HistoryViewModel.swift
//  MoneyGramm
//
//  Created by Mac on 08/07/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var transactions: [TransactionWithCategory] = []
    @Published var filteredTransactions: [TransactionWithCategory] = []
    @Published var isLoading = true
    @Published var searchText = ""
    @Published var selectedFilter: TransactionFilter = .all
    @Published var isAuthenticated = false
    
    var hasLoaded = false
    private var cancellables = Set<AnyCancellable>()
    private var supabaseManager = SupabaseManager.shared
    
    enum TransactionFilter: String, CaseIterable {
        case all = "All"
        case income = "Income"
        case expense = "Expenses"
        
        var transactionType: TransactionType? {
            switch self {
            case .all: return nil
            case .income: return .income
            case .expense: return .expense
            }
        }
    }
    
    init() {
        setupNotificationListeners()
        checkAuthStatus()
    }
    
    private func checkAuthStatus() {
        isAuthenticated = supabaseManager.isAuthenticated || supabaseManager.isDemoMode
    }
    
    private func setupNotificationListeners() {
        NotificationCenter.default.publisher(for: NSNotification.Name.transactionAdded)
            .sink { [weak self] _ in
                Task { @MainActor in
                    await self?.refreshData()
                }
            }
            .store(in: &cancellables)
        
        // Слушаем изменения состояния авторизации
        supabaseManager.$isAuthenticated
            .sink { [weak self] auth in
                Task { @MainActor in
                    guard let self else { return }
                    let isAuth = auth || self.supabaseManager.isDemoMode
                    self.isAuthenticated = isAuth
                    if isAuth {
                        await self.refreshData()
                    } else {
                        self.transactions = []
                        self.filteredTransactions = []
                        self.hasLoaded = false
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    func loadDataIfNeeded() async {
        guard !hasLoaded && isAuthenticated else { return }
        await loadData()
    }
    
    func refreshData() async {
        guard isAuthenticated else { return }
        hasLoaded = false
        await loadDataIfNeeded()
    }
    
    private func loadData() async {
        guard isAuthenticated else { return }
        
        isLoading = true
        defer {
            isLoading = false
            hasLoaded = true
        }
        
        do {
            let fetchedTransactionsWithCategories = await supabaseManager.fetchTransactionsWithCategories()
            transactions = fetchedTransactionsWithCategories
            applyFilters()
        } catch {
            print("Error loading transactions: \(error)")
        }
    }
    
    func applyFilters() {
        var filtered = transactions
        
        // Apply type filter
        if let type = selectedFilter.transactionType {
            filtered = filtered.filter { $0.transactionType == type }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { transaction in
                transaction.description.localizedCaseInsensitiveContains(searchText) ||
                transaction.category.name.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        filteredTransactions = filtered
    }
    
    // Computed property for grouped transactions by date
    var groupedTransactions: [(String, [TransactionWithCategory])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        formatter.locale = Locale(identifier: "en_US")
        
        let grouped = Dictionary(grouping: filteredTransactions) { transaction in
            formatter.string(from: transaction.transactionDate)
        }
        
        return grouped.sorted { first, second in
            let firstDate = formatter.date(from: first.key) ?? Date.distantPast
            let secondDate = formatter.date(from: second.key) ?? Date.distantPast
            return firstDate > secondDate
        }
    }
} 