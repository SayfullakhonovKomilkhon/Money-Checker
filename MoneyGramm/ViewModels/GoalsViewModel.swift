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
        isAuthenticated = supabaseManager.isAuthenticated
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
            .sink { [weak self] isAuthenticated in
                Task { @MainActor in
                    self?.isAuthenticated = isAuthenticated
                    if isAuthenticated {
                        await self?.refreshData()
                    } else {
                        // Сбрасываем данные при выходе из аккаунта
                        self?.goals = []
                        self?.savingsGoals = []
                        self?.plannedExpenses = []
                        self?.savings = []
                        self?.debts = []
                        self?.hasLoaded = false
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
            async let goalsResult = supabaseManager.fetchGoals()
            async let savingsGoalsResult = supabaseManager.fetchSavings()
            
            goals = await goalsResult
            savingsGoals = await savingsGoalsResult
            
            // Пока не используем остальные типы данных
            plannedExpenses = []
            savings = []
            debts = []
            
        } catch {
            print("Error loading goals data: \(error)")
        }
    }
    
    // Computed property to combine all goals
    var allGoals: [any GoalProtocol] {
        return (goals as [any GoalProtocol]) + (savingsGoals as [any GoalProtocol])
    }
} 