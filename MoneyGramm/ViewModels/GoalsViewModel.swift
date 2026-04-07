//
//  GoalsViewModel.swift
//  MoneyGramm
//
//  Created by Mac on 08/07/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class GoalsViewModel: ObservableObject {
    @Published var goals: [Goal] = []
    @Published var savingsGoals: [SavingsGoal] = []
    @Published var plannedExpenses: [PlannedExpense] = []
    @Published var savings: [Saving] = []
    @Published var debts: [Debt] = []
    @Published var isLoading = true
    @Published var isAuthenticated = false
    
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
        NotificationCenter.default.publisher(for: NSNotification.Name.goalAdded)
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
                        self.goals = []
                        self.savingsGoals = []
                        self.plannedExpenses = []
                        self.savings = []
                        self.debts = []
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
        
        async let goalsResult = supabaseManager.fetchGoals()
        async let savingsGoalsResult = supabaseManager.fetchSavings()
        async let plannedResult = supabaseManager.fetchPlannedExpenses()
        async let savingsItemsResult = supabaseManager.fetchSavingItems()
        async let debtsResult = supabaseManager.fetchDebts()
        
        goals = await goalsResult
        savingsGoals = await savingsGoalsResult
        plannedExpenses = await plannedResult
        savings = await savingsItemsResult
        debts = await debtsResult
    }
    
    // Computed property to combine all goals
    var allGoals: [any GoalProtocol] {
        return (goals as [any GoalProtocol]) + (savingsGoals as [any GoalProtocol])
    }
} 