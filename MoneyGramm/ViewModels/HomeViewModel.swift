//
//  HomeViewModel.swift
//  MoneyGramm
//
//  Created by Mac on 08/07/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var userBalance: UserBalance?
    @Published var recentTransactions: [TransactionWithCategory] = []
    @Published var chartData: [ChartData] = []
    @Published var isLoading = true
    @Published var isAuthenticated = false
    
    private var totalIncome: Decimal = 0
    private var totalExpenses: Decimal = 0
    var hasLoaded = false
    private var cancellables = Set<AnyCancellable>()
    
    private var supabaseManager = SupabaseManager.shared
    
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
        
        NotificationCenter.default.publisher(for: NSNotification.Name.balanceUpdated)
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
                        self.userBalance = nil
                        self.recentTransactions = []
                        self.chartData = []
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
            // Получаем баланс пользователя
            userBalance = await supabaseManager.fetchUserBalance()
            
            // Получаем транзакции с категориями
            let transactionsWithCategories = await supabaseManager.fetchTransactionsWithCategories()
            recentTransactions = transactionsWithCategories.prefix(4).map { $0 }
            
            // Вычисляем общие доходы и расходы
            let incomeTransactions = transactionsWithCategories.filter { $0.transactionType == .income }
            let expenseTransactions = transactionsWithCategories.filter { $0.transactionType == .expense }
            
            totalIncome = Decimal(incomeTransactions.reduce(0) { $0 + $1.amount })
            totalExpenses = Decimal(expenseTransactions.reduce(0) { $0 + $1.amount })
            
            updateChartDataWithRealData()
            
        } catch {
            print("Error loading data: \(error)")
            setDefaultChartData()
        }
    }
    
    private func updateChartDataWithRealData() {
        let incomeAmount = Double(truncating: NSDecimalNumber(decimal: totalIncome))
        let expensesAmount = Double(truncating: NSDecimalNumber(decimal: totalExpenses))
        let balanceAmount = userBalance?.balance ?? 0
        
        chartData = [
            ChartData(category: "Income", amount: incomeAmount, color: .green),
            ChartData(category: "Expenses", amount: expensesAmount, color: .red),
            ChartData(category: "Balance", amount: max(balanceAmount, 0), color: .blue)
        ]
    }
    
    private func setDefaultChartData() {
        chartData = [
            ChartData(category: "Доходы", amount: 0, color: .blue),
            ChartData(category: "Расходы", amount: 0, color: .red),
            ChartData(category: "Остаток", amount: 0, color: .green)
        ]
    }
} 