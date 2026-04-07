//
//  SupabaseManager.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation
import Combine

#if canImport(Supabase)
import Supabase
#endif

@MainActor
class SupabaseManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    
    static let shared = SupabaseManager()
    
    #if canImport(Supabase)
    private let client: SupabaseClient
    #endif
    
    // MARK: - In-memory demo storage
    private var demoTransactionsWithCategories: [TransactionWithCategory] = []
    private var demoBalance: UserBalance?
    private var demoCategories: [Category] = []
    private var demoGoals: [Goal] = []
    private var demoSavingsGoals: [SavingsGoal] = []
    private var demoPlannedExpenses: [PlannedExpense] = []
    private var demoSavings: [Saving] = []
    private var demoDebts: [Debt] = []
    
    private init() {
        #if canImport(Supabase)
        self.client = SupabaseClient(
            supabaseURL: URL(string: Config.supabaseURL)!,
            supabaseKey: Config.supabaseAnonKey
        )
        loadDemoUser()
        Task { await checkAuthStatus() }
        #else
        loadDemoUser()
        #endif
    }
    
    var isDemoMode: Bool {
        guard let user = currentUser else { return false }
        return user.id.uuidString.hasPrefix("79594d62-5472-4d5a-8743-86788")
    }
}

// MARK: - Authentication
extension SupabaseManager {
    func checkAuthStatus() async {
        print("🔍 DEBUG: Starting checkAuthStatus")
        
        #if canImport(Supabase)
        print("✅ DEBUG: Supabase SDK is available")
        
        let isConnected = await testSupabaseConnection()
        if !isConnected {
            print("❌ DEBUG: Cannot connect to Supabase, keeping demo mode")
            return
        }
        
        await checkTablesExist()
        
        do {
            print("🌐 DEBUG: Attempting to get session...")
            let session = try await client.auth.session
            let authUser = session.user
            
            print("👤 DEBUG: Auth user ID: \(authUser.id)")
            
            let userProfile: User? = try await client
                .from("users")
                .select()
                .eq("id", value: authUser.id)
                .single()
                .execute()
                .value
            
            if let profile = userProfile {
                print("✅ DEBUG: Found user profile: \(profile.fullName)")
                currentUser = profile
                isAuthenticated = true
            } else {
                let newProfile = User(
                    id: authUser.id,
                    fullName: authUser.email?.components(separatedBy: "@").first ?? "User",
                    avatarUrl: nil,
                    createdAt: Date(),
                    updatedAt: Date()
                )
                
                try await client
                    .from("users")
                    .insert(newProfile)
                    .execute()
                
                currentUser = newProfile
                isAuthenticated = true
                print("✅ DEBUG: Created new user profile")
            }
        } catch {
            print("❌ DEBUG: Auth check failed, keeping demo mode: \(error)")
        }
        #else
        print("⚠️ DEBUG: Supabase SDK not available")
        #endif
    }
    
    private func loadDemoUser() {
        let demoUserId = UUID(uuidString: "79594d62-5472-4d5a-8743-86788f8b8b8b")!
        currentUser = User(
            id: demoUserId,
            fullName: "Demo User",
            avatarUrl: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
        isAuthenticated = true
        setupDemoData(userId: demoUserId)
    }
    
    private func setupDemoData(userId: UUID) {
        let catSalary = Category(id: UUID(uuidString: "a1a1a1a1-0001-0001-0001-000000000001")!, userId: userId, name: "Зарплата", icon: "dollarsign.circle.fill", color: "#4CAF50", createdAt: Date())
        let catFood = Category(id: UUID(uuidString: "a1a1a1a1-0002-0002-0002-000000000002")!, userId: userId, name: "Продукты", icon: "cart.fill", color: "#FF6B6B", createdAt: Date())
        let catTransport = Category(id: UUID(uuidString: "a1a1a1a1-0003-0003-0003-000000000003")!, userId: userId, name: "Транспорт", icon: "car.fill", color: "#9C27B0", createdAt: Date())
        let catFreelance = Category(id: UUID(uuidString: "a1a1a1a1-0004-0004-0004-000000000004")!, userId: userId, name: "Фриланс", icon: "laptopcomputer", color: "#2196F3", createdAt: Date())
        let catEntertain = Category(id: UUID(uuidString: "a1a1a1a1-0005-0005-0005-000000000005")!, userId: userId, name: "Развлечения", icon: "gamecontroller.fill", color: "#45B7D1", createdAt: Date())
        let catHealth = Category(id: UUID(uuidString: "a1a1a1a1-0006-0006-0006-000000000006")!, userId: userId, name: "Здоровье", icon: "heart.fill", color: "#96CEB4", createdAt: Date())
        let catEducation = Category(id: UUID(uuidString: "a1a1a1a1-0007-0007-0007-000000000007")!, userId: userId, name: "Образование", icon: "book.fill", color: "#FECA57", createdAt: Date())
        let catShopping = Category(id: UUID(uuidString: "a1a1a1a1-0008-0008-0008-000000000008")!, userId: userId, name: "Покупки", icon: "bag.fill", color: "#E91E63", createdAt: Date())
        
        demoCategories = [catSalary, catFood, catTransport, catFreelance, catEntertain, catHealth, catEducation, catShopping]
        
        demoTransactionsWithCategories = [
            TransactionWithCategory(id: UUID(), userId: userId, amount: 1200.0, description: "Зарплата за месяц", transactionDate: Date().addingTimeInterval(-86400 * 7), transactionType: .income, category: catSalary),
            TransactionWithCategory(id: UUID(), userId: userId, amount: 85.50, description: "Продукты в магазине", transactionDate: Date().addingTimeInterval(-86400 * 2), transactionType: .expense, category: catFood),
            TransactionWithCategory(id: UUID(), userId: userId, amount: 45.00, description: "Заправка", transactionDate: Date().addingTimeInterval(-86400), transactionType: .expense, category: catTransport),
            TransactionWithCategory(id: UUID(), userId: userId, amount: 200.0, description: "Веб-разработка", transactionDate: Date(), transactionType: .income, category: catFreelance),
        ]
        
        demoBalance = UserBalance(id: UUID(), userId: userId, balance: 2500.0, currency: "USD", updatedAt: Date())
        
        demoGoals = [
            Goal(id: UUID(), userId: userId, title: "Отпуск на море", targetAmount: 500000, currentAmount: 320000, dueDate: "2026-12-31"),
            Goal(id: UUID(), userId: userId, title: "Новый ноутбук", targetAmount: 150000, currentAmount: 80000, dueDate: "2026-09-15"),
        ]
        
        demoSavingsGoals = [
            SavingsGoal(id: UUID(), userId: userId, title: "Экстренный фонд", targetAmount: 1000000, currentAmount: 650000, monthlyContribution: 50000, deadline: Date().addingTimeInterval(86400 * 180), category: "Emergency", createdAt: Date().addingTimeInterval(-86400 * 60)),
            SavingsGoal(id: UUID(), userId: userId, title: "Инвестиционный портфель", targetAmount: 2500000, currentAmount: 1200000, monthlyContribution: 100000, deadline: Date().addingTimeInterval(86400 * 365), category: "Investment", createdAt: Date().addingTimeInterval(-86400 * 90)),
        ]
        
        demoPlannedExpenses = [
            PlannedExpense(id: UUID(), userId: userId, title: "Оплата страховки", amount: 45000, paidAmount: 15000, date: "2026-05-01", notificationEnabled: true),
            PlannedExpense(id: UUID(), userId: userId, title: "Техобслуживание авто", amount: 25000, paidAmount: 0, date: "2026-06-15", notificationEnabled: false),
        ]
        
        demoSavings = [
            Saving(id: UUID(), userId: userId, title: "Вклад в банке", amount: 500000, type: "investment", createdAt: "2026-01-15"),
            Saving(id: UUID(), userId: userId, title: "Кэшбэк за месяц", amount: 12000, type: "cashback", createdAt: "2026-03-01"),
        ]
        
        demoDebts = [
            Debt(id: UUID(), userId: userId, title: "Долг другу", amount: 30000, paidAmount: 0, dueDate: "2026-04-15", status: "pending"),
            Debt(id: UUID(), userId: userId, title: "Рассрочка за телефон", amount: 15000, paidAmount: 5000, dueDate: "2026-08-01", status: "partial"),
        ]
    }
    
    func signUp(email: String, password: String, fullName: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        #if canImport(Supabase)
        let authResponse = try await client.auth.signUp(
            email: email,
            password: password
        )
        
        let authUser = authResponse.user
        
        let newProfile = User(
            id: authUser.id,
            fullName: fullName,
            avatarUrl: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        try await client
            .from("users")
            .insert(newProfile)
            .execute()
        
        currentUser = newProfile
        isAuthenticated = true
        #else
        // Демо-режим: создаем локального пользователя
        let demoUser = User(
            id: UUID(),
            fullName: fullName,
            avatarUrl: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
        currentUser = demoUser
        isAuthenticated = true
        #endif
    }
    
    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        #if canImport(Supabase)
        let authResponse = try await client.auth.signIn(
            email: email,
            password: password
        )
        
        let authUser = authResponse.user
        
        // Получаем профиль пользователя из таблицы users
        let userProfile: User? = try await client
            .from("users")
            .select()
            .eq("id", value: authUser.id)
            .single()
            .execute()
            .value
        
        currentUser = userProfile
        isAuthenticated = true
        #else
        if currentUser == nil { loadDemoUser() }
        isAuthenticated = true
        #endif
    }
    
    func signOut() async throws {
        #if canImport(Supabase)
        try await client.auth.signOut()
        #endif
        currentUser = nil
        isAuthenticated = false
    }
    
    // Обновление профиля пользователя
    func updateUserProfile(fullName: String, avatarUrl: String?) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        if isDemoMode {
            let updatedUser = User(
                id: user.id,
                fullName: fullName,
                avatarUrl: avatarUrl,
                createdAt: user.createdAt,
                updatedAt: Date()
            )
            self.currentUser = updatedUser
            return
        }
        
        let updatedProfile = User(
            id: user.id,
            fullName: fullName,
            avatarUrl: avatarUrl,
            createdAt: user.createdAt,
            updatedAt: Date()
        )
        
        try await client
            .from("users")
            .update(updatedProfile)
            .eq("id", value: user.id)
            .execute()
        
        currentUser = updatedProfile
        #else
        // Демо-режим: обновляем локально
        if let currentUser = currentUser {
            let updatedUser = User(
                id: currentUser.id,
                fullName: fullName,
                avatarUrl: avatarUrl,
                createdAt: currentUser.createdAt,
                updatedAt: Date()
            )
            self.currentUser = updatedUser
        }
        #endif
    }
}

// MARK: - Data Operations
extension SupabaseManager {
    // MARK: - User Balance
    func fetchUserBalance() async -> UserBalance? {
        #if canImport(Supabase)
        if isDemoMode { return demoBalance }
        guard let user = currentUser else { return nil }
        
        do {
            let balance: UserBalance? = try await client
                .from("user_balance")
                .select()
                .eq("user_id", value: user.id)
                .single()
                .execute()
                .value
            
            return balance
        } catch {
            print("Failed to fetch user balance: \(error)")
            return nil
        }
        #else
        return demoBalance
        #endif
    }
    
    func updateUserBalance(_ balance: Double) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            let userId = currentUser?.id ?? UUID()
            demoBalance = UserBalance(id: UUID(), userId: userId, balance: balance, currency: demoBalance?.currency ?? "USD", updatedAt: Date())
            return
        }
        guard let user = currentUser else { return }
        
        let balanceData = UserBalance(
            id: UUID(),
            userId: user.id,
            balance: balance,
            currency: "USD",
            updatedAt: Date()
        )
        
        try await client
            .from("user_balance")
            .upsert(balanceData)
            .execute()
        #else
        let userId = currentUser?.id ?? UUID()
        demoBalance = UserBalance(id: UUID(), userId: userId, balance: balance, currency: demoBalance?.currency ?? "USD", updatedAt: Date())
        #endif
    }
    
    // MARK: - Transactions
    func fetchTransactions() async -> [Transaction] {
        #if canImport(Supabase)
        if isDemoMode {
            return demoTransactionsWithCategories.map { twc in
                Transaction(
                    id: twc.id,
                    userId: twc.userId,
                    categoryId: twc.category.id,
                    amount: twc.amount,
                    description: twc.description,
                    transactionDate: twc.transactionDate,
                    transactionType: twc.transactionType,
                    inputMethod: .manual,
                    createdAt: twc.transactionDate
                )
            }
        }
        guard let user = currentUser else { return [] }
        
        do {
            let transactions: [Transaction] = try await client
                .from("transactions")
                .select()
                .eq("user_id", value: user.id)
                .order("transaction_date", ascending: false)
                .execute()
                .value
            
            return transactions
        } catch {
            print("Failed to fetch transactions: \(error)")
            return []
        }
        #else
        return demoTransactionsWithCategories.map { twc in
            Transaction(
                id: twc.id,
                userId: twc.userId,
                categoryId: twc.category.id,
                amount: twc.amount,
                description: twc.description,
                transactionDate: twc.transactionDate,
                transactionType: twc.transactionType,
                inputMethod: .manual,
                createdAt: twc.transactionDate
            )
        }
        #endif
    }
    
    func addTransaction(_ transaction: Transaction) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            let category = demoCategories.first(where: { $0.id == transaction.categoryId })
                ?? Category(id: transaction.categoryId ?? UUID(), userId: transaction.userId, name: "Другое", icon: "tag.fill", color: "#9E9E9E", createdAt: Date())
            let twc = TransactionWithCategory(
                id: transaction.id,
                userId: currentUser?.id ?? transaction.userId,
                amount: transaction.amount,
                description: transaction.description,
                transactionDate: transaction.transactionDate,
                transactionType: transaction.transactionType,
                category: category
            )
            demoTransactionsWithCategories.insert(twc, at: 0)
            if let bal = demoBalance {
                var newBalance = bal.balance
                switch transaction.transactionType {
                case .income: newBalance += transaction.amount
                case .expense: newBalance -= transaction.amount
                }
                demoBalance = UserBalance(id: bal.id, userId: bal.userId, balance: newBalance, currency: bal.currency, updatedAt: Date())
            }
            return
        }
        guard let user = currentUser else { return }
        
        // Создаем транзакцию с user_id текущего пользователя
        let userTransaction = Transaction(
            id: transaction.id,
            userId: user.id,
            categoryId: transaction.categoryId,
            amount: transaction.amount,
            description: transaction.description,
            transactionDate: transaction.transactionDate,
            transactionType: transaction.transactionType,
            inputMethod: transaction.inputMethod,
            createdAt: transaction.createdAt
        )
        
        try await client
            .from("transactions")
            .insert(userTransaction)
            .execute()
        #else
        let category = demoCategories.first(where: { $0.id == transaction.categoryId })
            ?? Category(id: transaction.categoryId ?? UUID(), userId: transaction.userId, name: "Другое", icon: "tag.fill", color: "#9E9E9E", createdAt: Date())
        
        let twc = TransactionWithCategory(
            id: transaction.id,
            userId: currentUser?.id ?? transaction.userId,
            amount: transaction.amount,
            description: transaction.description,
            transactionDate: transaction.transactionDate,
            transactionType: transaction.transactionType,
            category: category
        )
        demoTransactionsWithCategories.insert(twc, at: 0)
        
        if let bal = demoBalance {
            var newBalance = bal.balance
            switch transaction.transactionType {
            case .income:
                newBalance += transaction.amount
            case .expense:
                newBalance -= transaction.amount
            }
            demoBalance = UserBalance(id: bal.id, userId: bal.userId, balance: newBalance, currency: bal.currency, updatedAt: Date())
        }
        #endif
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            if let index = demoTransactionsWithCategories.firstIndex(where: { $0.id == transaction.id }) {
                let category = demoCategories.first(where: { $0.id == transaction.categoryId }) ?? demoTransactionsWithCategories[index].category
                demoTransactionsWithCategories[index] = TransactionWithCategory(
                    id: transaction.id, userId: currentUser?.id ?? transaction.userId,
                    amount: transaction.amount, description: transaction.description,
                    transactionDate: transaction.transactionDate, transactionType: transaction.transactionType,
                    category: category
                )
            }
            return
        }
        guard let user = currentUser else { return }
        
        // Проверяем, что транзакция принадлежит текущему пользователю
        let userTransaction = Transaction(
            id: transaction.id,
            userId: user.id,
            categoryId: transaction.categoryId,
            amount: transaction.amount,
            description: transaction.description,
            transactionDate: transaction.transactionDate,
            transactionType: transaction.transactionType,
            inputMethod: transaction.inputMethod,
            createdAt: transaction.createdAt
        )
        
        try await client
            .from("transactions")
            .update(userTransaction)
            .eq("id", value: transaction.id)
            .eq("user_id", value: user.id) // Дополнительная проверка безопасности
            .execute()
        #else
        if let index = demoTransactionsWithCategories.firstIndex(where: { $0.id == transaction.id }) {
            let category = demoCategories.first(where: { $0.id == transaction.categoryId }) ?? demoTransactionsWithCategories[index].category
            demoTransactionsWithCategories[index] = TransactionWithCategory(
                id: transaction.id, userId: currentUser?.id ?? transaction.userId,
                amount: transaction.amount, description: transaction.description,
                transactionDate: transaction.transactionDate, transactionType: transaction.transactionType,
                category: category
            )
        }
        #endif
    }
    
    func deleteTransaction(_ transactionId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoTransactionsWithCategories.removeAll(where: { $0.id == transactionId })
            return
        }
        guard let user = currentUser else { return }
        
        try await client
            .from("transactions")
            .delete()
            .eq("id", value: transactionId)
            .eq("user_id", value: user.id) // Проверяем, что транзакция принадлежит пользователю
            .execute()
        #else
        demoTransactionsWithCategories.removeAll(where: { $0.id == transactionId })
        #endif
    }
    
    // MARK: - Goals
    func fetchGoals() async -> [Goal] {
        #if canImport(Supabase)
        if isDemoMode { return demoGoals }
        guard let user = currentUser else { return [] }
        
        do {
            let goals: [Goal] = try await client
                .from("goals")
                .select()
                .eq("user_id", value: user.id)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            return goals
        } catch {
            print("Failed to fetch goals: \(error)")
            return []
        }
        #else
        return demoGoals
        #endif
    }
    
    func addGoal(_ goal: Goal) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoGoals.append(Goal(id: goal.id, userId: currentUser?.id ?? goal.userId, title: goal.title, targetAmount: goal.targetAmount, currentAmount: goal.currentAmount, dueDate: goal.formattedDueDate))
            return
        }
        guard let user = currentUser else { return }
        
        let userGoal = Goal(
            id: goal.id,
            userId: user.id,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentAmount: goal.currentAmount,
            dueDate: goal.formattedDueDate
        )
        
        try await client
            .from("goals")
            .insert(userGoal)
            .execute()
        #else
        demoGoals.append(Goal(id: goal.id, userId: currentUser?.id ?? goal.userId, title: goal.title, targetAmount: goal.targetAmount, currentAmount: goal.currentAmount, dueDate: goal.formattedDueDate))
        #endif
    }
    
    func updateGoal(_ goal: Goal) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            if let index = demoGoals.firstIndex(where: { $0.id == goal.id }) {
                demoGoals[index] = Goal(id: goal.id, userId: currentUser?.id ?? goal.userId, title: goal.title, targetAmount: goal.targetAmount, currentAmount: goal.currentAmount, dueDate: goal.formattedDueDate)
            }
            return
        }
        guard let user = currentUser else { return }
        
        let userGoal = Goal(
            id: goal.id,
            userId: user.id,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentAmount: goal.currentAmount,
            dueDate: goal.formattedDueDate
        )
        
        try await client
            .from("goals")
            .update(userGoal)
            .eq("id", value: goal.id)
            .eq("user_id", value: user.id)
            .execute()
        #else
        if let index = demoGoals.firstIndex(where: { $0.id == goal.id }) {
            demoGoals[index] = Goal(id: goal.id, userId: currentUser?.id ?? goal.userId, title: goal.title, targetAmount: goal.targetAmount, currentAmount: goal.currentAmount, dueDate: goal.formattedDueDate)
        }
        #endif
    }
    
    func deleteGoal(_ goalId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoGoals.removeAll(where: { $0.id == goalId })
            return
        }
        guard let user = currentUser else { return }
        
        try await client
            .from("goals")
            .delete()
            .eq("id", value: goalId)
            .eq("user_id", value: user.id) // Проверяем, что цель принадлежит пользователю
            .execute()
        #else
        demoGoals.removeAll(where: { $0.id == goalId })
        #endif
    }
    
    // MARK: - Savings
    func fetchSavings() async -> [SavingsGoal] {
        #if canImport(Supabase)
        if isDemoMode { return demoSavingsGoals }
        guard let user = currentUser else { return [] }
        
        do {
            let savings: [SavingsGoal] = try await client
                .from("savings_goals")
                .select()
                .eq("user_id", value: user.id)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            return savings
        } catch {
            print("Failed to fetch savings: \(error)")
            return []
        }
        #else
        return demoSavingsGoals
        #endif
    }
    
    func addSavingsGoal(_ savings: SavingsGoal) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoSavingsGoals.append(SavingsGoal(id: savings.id, userId: currentUser?.id ?? savings.userId, title: savings.title, targetAmount: savings.targetAmount, currentAmount: savings.currentAmount, monthlyContribution: savings.monthlyContribution, deadline: savings.deadline, category: savings.category, createdAt: savings.createdAt))
            return
        }
        guard let user = currentUser else { return }
        
        // Создаем цель сбережений с user_id текущего пользователя
        let userSavings = SavingsGoal(
            id: savings.id,
            userId: user.id,
            title: savings.title,
            targetAmount: savings.targetAmount,
            currentAmount: savings.currentAmount,
            monthlyContribution: savings.monthlyContribution,
            deadline: savings.deadline,
            category: savings.category,
            createdAt: savings.createdAt
        )
        
        try await client
            .from("savings_goals")
            .insert(userSavings)
            .execute()
        #else
        demoSavingsGoals.append(SavingsGoal(id: savings.id, userId: currentUser?.id ?? savings.userId, title: savings.title, targetAmount: savings.targetAmount, currentAmount: savings.currentAmount, monthlyContribution: savings.monthlyContribution, deadline: savings.deadline, category: savings.category, createdAt: savings.createdAt))
        #endif
    }
    
    func updateSavingsGoal(_ savings: SavingsGoal) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            if let index = demoSavingsGoals.firstIndex(where: { $0.id == savings.id }) {
                demoSavingsGoals[index] = SavingsGoal(id: savings.id, userId: currentUser?.id ?? savings.userId, title: savings.title, targetAmount: savings.targetAmount, currentAmount: savings.currentAmount, monthlyContribution: savings.monthlyContribution, deadline: savings.deadline, category: savings.category, createdAt: savings.createdAt)
            }
            return
        }
        guard let user = currentUser else { return }
        
        // Проверяем, что цель сбережений принадлежит текущему пользователю
        let userSavings = SavingsGoal(
            id: savings.id,
            userId: user.id,
            title: savings.title,
            targetAmount: savings.targetAmount,
            currentAmount: savings.currentAmount,
            monthlyContribution: savings.monthlyContribution,
            deadline: savings.deadline,
            category: savings.category,
            createdAt: savings.createdAt
        )
        
        try await client
            .from("savings_goals")
            .update(userSavings)
            .eq("id", value: savings.id)
            .eq("user_id", value: user.id) // Дополнительная проверка безопасности
            .execute()
        #else
        if let index = demoSavingsGoals.firstIndex(where: { $0.id == savings.id }) {
            demoSavingsGoals[index] = SavingsGoal(id: savings.id, userId: currentUser?.id ?? savings.userId, title: savings.title, targetAmount: savings.targetAmount, currentAmount: savings.currentAmount, monthlyContribution: savings.monthlyContribution, deadline: savings.deadline, category: savings.category, createdAt: savings.createdAt)
        }
        #endif
    }
    
    func deleteSavingsGoal(_ savingsId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoSavingsGoals.removeAll(where: { $0.id == savingsId })
            return
        }
        guard let user = currentUser else { return }
        
        try await client
            .from("savings_goals")
            .delete()
            .eq("id", value: savingsId)
            .eq("user_id", value: user.id) // Проверяем, что цель сбережений принадлежит пользователю
            .execute()
        #else
        demoSavingsGoals.removeAll(where: { $0.id == savingsId })
        #endif
    }
    
    // MARK: - Categories
    func fetchCategories() async -> [Category] {
        #if canImport(Supabase)
        if isDemoMode { return demoCategories }
        guard let user = currentUser else { return [] }
        
        do {
            let categories: [Category] = try await client
                .from("categories")
                .select()
                .eq("user_id", value: user.id)
                .order("name", ascending: true)
                .execute()
                .value
            
            return categories
        } catch {
            print("Failed to fetch categories: \(error)")
            return []
        }
        #else
        return demoCategories
        #endif
    }
    
    func addCategory(_ category: Category) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            let cat = Category(id: category.id, userId: currentUser?.id, name: category.name, icon: category.icon, color: category.color, createdAt: category.createdAt)
            demoCategories.append(cat)
            return
        }
        guard let user = currentUser else { return }
        
        // Создаем категорию с user_id текущего пользователя
        let userCategory = Category(
            id: category.id,
            userId: user.id,
            name: category.name,
            icon: category.icon,
            color: category.color,
            createdAt: category.createdAt
        )
        
        try await client
            .from("categories")
            .insert(userCategory)
            .execute()
        #else
        let cat = Category(id: category.id, userId: currentUser?.id, name: category.name, icon: category.icon, color: category.color, createdAt: category.createdAt)
        demoCategories.append(cat)
        #endif
    }
    
    func updateCategory(_ category: Category) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            if let index = demoCategories.firstIndex(where: { $0.id == category.id }) {
                demoCategories[index] = Category(id: category.id, userId: currentUser?.id, name: category.name, icon: category.icon, color: category.color, createdAt: category.createdAt)
            }
            return
        }
        guard let user = currentUser else { return }
        
        // Проверяем, что категория принадлежит текущему пользователю
        let userCategory = Category(
            id: category.id,
            userId: user.id,
            name: category.name,
            icon: category.icon,
            color: category.color,
            createdAt: category.createdAt
        )
        
        try await client
            .from("categories")
            .update(userCategory)
            .eq("id", value: category.id)
            .eq("user_id", value: user.id) // Дополнительная проверка безопасности
            .execute()
        #else
        if let index = demoCategories.firstIndex(where: { $0.id == category.id }) {
            demoCategories[index] = Category(id: category.id, userId: currentUser?.id, name: category.name, icon: category.icon, color: category.color, createdAt: category.createdAt)
        }
        #endif
    }
    
    func deleteCategory(_ categoryId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoCategories.removeAll(where: { $0.id == categoryId })
            return
        }
        guard let user = currentUser else { return }
        
        try await client
            .from("categories")
            .delete()
            .eq("id", value: categoryId)
            .eq("user_id", value: user.id)
            .execute()
        #else
        demoCategories.removeAll(where: { $0.id == categoryId })
        #endif
    }
    
    // MARK: - Transactions with Categories (Join)
    func fetchTransactionsWithCategories() async -> [TransactionWithCategory] {
        print("🔍 DEBUG: Starting fetchTransactionsWithCategories")
        
        #if canImport(Supabase)
        if isDemoMode {
            print("📦 DEBUG: Returning demo transactions")
            return demoTransactionsWithCategories.sorted { $0.transactionDate > $1.transactionDate }
        }
        print("✅ DEBUG: Supabase SDK is available")
        guard let user = currentUser else { 
            print("❌ DEBUG: No current user")
            return [] 
        }
        
        print("👤 DEBUG: Current user ID: \(user.id)")
        
        do {
            print("🌐 DEBUG: Attempting to fetch from Supabase...")
            let transactionsWithCategories: [TransactionWithCategory] = try await client
                .from("transactions")
                .select("""
                    id,
                    user_id,
                    amount,
                    description,
                    transaction_date,
                    transaction_type,
                    categories!inner(
                        id,
                        name,
                        icon,
                        color
                    )
                """)
                .eq("user_id", value: user.id)
                .order("transaction_date", ascending: false)
                .execute()
                .value
            
            print("✅ DEBUG: Successfully fetched \(transactionsWithCategories.count) transactions from Supabase")
            return transactionsWithCategories
        } catch {
            print("❌ DEBUG: Failed to fetch transactions with categories: \(error)")
            return []
        }
        #else
        return demoTransactionsWithCategories.sorted { $0.transactionDate > $1.transactionDate }
        #endif
    }
    
    // MARK: - Planned Expenses
    func fetchPlannedExpenses() async -> [PlannedExpense] {
        #if canImport(Supabase)
        if isDemoMode { return demoPlannedExpenses }
        guard let user = currentUser else { return [] }
        do {
            let expenses: [PlannedExpense] = try await client.from("planned_expenses").select().eq("user_id", value: user.id).execute().value
            return expenses
        } catch {
            print("Failed to fetch planned expenses: \(error)")
            return []
        }
        #else
        return demoPlannedExpenses
        #endif
    }
    
    // MARK: - Saving Items
    func fetchSavingItems() async -> [Saving] {
        #if canImport(Supabase)
        if isDemoMode { return demoSavings }
        guard let user = currentUser else { return [] }
        do {
            let items: [Saving] = try await client.from("savings").select().eq("user_id", value: user.id).execute().value
            return items
        } catch {
            print("Failed to fetch savings: \(error)")
            return []
        }
        #else
        return demoSavings
        #endif
    }
    
    // MARK: - Debts
    func fetchDebts() async -> [Debt] {
        #if canImport(Supabase)
        if isDemoMode { return demoDebts }
        guard let user = currentUser else { return [] }
        do {
            let debts: [Debt] = try await client.from("debts").select().eq("user_id", value: user.id).execute().value
            return debts
        } catch {
            print("Failed to fetch debts: \(error)")
            return []
        }
        #else
        return demoDebts
        #endif
    }
    
    // MARK: - Debts CRUD
    
    func addDebt(_ debt: Debt) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoDebts.append(Debt(id: debt.id, userId: currentUser?.id ?? debt.userId, title: debt.title, amount: debt.amount, paidAmount: debt.paidAmount, dueDate: debt.dueDate, status: debt.status))
            return
        }
        guard let user = currentUser else { return }
        let userDebt = Debt(id: debt.id, userId: user.id, title: debt.title, amount: debt.amount, paidAmount: debt.paidAmount, dueDate: debt.dueDate, status: debt.status)
        try await client.from("debts").insert(userDebt).execute()
        #else
        demoDebts.append(Debt(id: debt.id, userId: currentUser?.id ?? debt.userId, title: debt.title, amount: debt.amount, paidAmount: debt.paidAmount, dueDate: debt.dueDate, status: debt.status))
        #endif
    }
    
    func updateDebt(_ debt: Debt) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            if let index = demoDebts.firstIndex(where: { $0.id == debt.id }) {
                demoDebts[index] = Debt(id: debt.id, userId: currentUser?.id ?? debt.userId, title: debt.title, amount: debt.amount, paidAmount: debt.paidAmount, dueDate: debt.dueDate, status: debt.autoStatus)
            }
            return
        }
        guard let user = currentUser else { return }
        let userDebt = Debt(id: debt.id, userId: user.id, title: debt.title, amount: debt.amount, paidAmount: debt.paidAmount, dueDate: debt.dueDate, status: debt.autoStatus)
        try await client.from("debts").update(userDebt).eq("id", value: debt.id).eq("user_id", value: user.id).execute()
        #else
        if let index = demoDebts.firstIndex(where: { $0.id == debt.id }) {
            demoDebts[index] = Debt(id: debt.id, userId: currentUser?.id ?? debt.userId, title: debt.title, amount: debt.amount, paidAmount: debt.paidAmount, dueDate: debt.dueDate, status: debt.autoStatus)
        }
        #endif
    }
    
    func deleteDebt(_ debtId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoDebts.removeAll { $0.id == debtId }
            return
        }
        guard let user = currentUser else { return }
        try await client.from("debts").delete().eq("id", value: debtId).eq("user_id", value: user.id).execute()
        #else
        demoDebts.removeAll { $0.id == debtId }
        #endif
    }
    
    // MARK: - Planned Expenses CRUD
    
    func addPlannedExpense(_ expense: PlannedExpense) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoPlannedExpenses.append(PlannedExpense(id: expense.id, userId: currentUser?.id ?? expense.userId, title: expense.title, amount: expense.amount, paidAmount: expense.paidAmount, date: expense.date, notificationEnabled: expense.notificationEnabled))
            return
        }
        guard let user = currentUser else { return }
        let userExpense = PlannedExpense(id: expense.id, userId: user.id, title: expense.title, amount: expense.amount, paidAmount: expense.paidAmount, date: expense.date, notificationEnabled: expense.notificationEnabled)
        try await client.from("planned_expenses").insert(userExpense).execute()
        #else
        demoPlannedExpenses.append(PlannedExpense(id: expense.id, userId: currentUser?.id ?? expense.userId, title: expense.title, amount: expense.amount, paidAmount: expense.paidAmount, date: expense.date, notificationEnabled: expense.notificationEnabled))
        #endif
    }
    
    func updatePlannedExpense(_ expense: PlannedExpense) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            if let index = demoPlannedExpenses.firstIndex(where: { $0.id == expense.id }) {
                demoPlannedExpenses[index] = PlannedExpense(id: expense.id, userId: currentUser?.id ?? expense.userId, title: expense.title, amount: expense.amount, paidAmount: expense.paidAmount, date: expense.date, notificationEnabled: expense.notificationEnabled)
            }
            return
        }
        guard let user = currentUser else { return }
        let userExpense = PlannedExpense(id: expense.id, userId: user.id, title: expense.title, amount: expense.amount, paidAmount: expense.paidAmount, date: expense.date, notificationEnabled: expense.notificationEnabled)
        try await client.from("planned_expenses").update(userExpense).eq("id", value: expense.id).eq("user_id", value: user.id).execute()
        #else
        if let index = demoPlannedExpenses.firstIndex(where: { $0.id == expense.id }) {
            demoPlannedExpenses[index] = PlannedExpense(id: expense.id, userId: currentUser?.id ?? expense.userId, title: expense.title, amount: expense.amount, paidAmount: expense.paidAmount, date: expense.date, notificationEnabled: expense.notificationEnabled)
        }
        #endif
    }
    
    func deletePlannedExpense(_ expenseId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoPlannedExpenses.removeAll { $0.id == expenseId }
            return
        }
        guard let user = currentUser else { return }
        try await client.from("planned_expenses").delete().eq("id", value: expenseId).eq("user_id", value: user.id).execute()
        #else
        demoPlannedExpenses.removeAll { $0.id == expenseId }
        #endif
    }
    
    // MARK: - Savings Items CRUD
    
    func addSaving(_ saving: Saving) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoSavings.append(Saving(id: saving.id, userId: currentUser?.id ?? saving.userId, title: saving.title, amount: saving.amount, type: saving.type, createdAt: saving.createdAt))
            return
        }
        guard let user = currentUser else { return }
        let userSaving = Saving(id: saving.id, userId: user.id, title: saving.title, amount: saving.amount, type: saving.type, createdAt: saving.createdAt)
        try await client.from("savings").insert(userSaving).execute()
        #else
        demoSavings.append(Saving(id: saving.id, userId: currentUser?.id ?? saving.userId, title: saving.title, amount: saving.amount, type: saving.type, createdAt: saving.createdAt))
        #endif
    }
    
    func deleteSaving(_ savingId: UUID) async throws {
        #if canImport(Supabase)
        if isDemoMode {
            demoSavings.removeAll { $0.id == savingId }
            return
        }
        guard let user = currentUser else { return }
        try await client.from("savings").delete().eq("id", value: savingId).eq("user_id", value: user.id).execute()
        #else
        demoSavings.removeAll { $0.id == savingId }
        #endif
    }
    
    // MARK: - Test Connection
    func testSupabaseConnection() async -> Bool {
        print("🔍 DEBUG: Testing Supabase connection...")
        
        #if canImport(Supabase)
        if isDemoMode {
            print("📦 DEBUG: In demo mode, skipping connection test")
            return false
        }
        do {
            // Пробуем получить список таблиц через простой запрос
            print("🌐 DEBUG: Attempting to connect to Supabase...")
            
            // Проверяем подключение через простой запрос к таблице users
            let _: [User] = try await client
                .from("users")
                .select()
                .limit(1)
                .execute()
                .value
            
            print("✅ DEBUG: Successfully connected to Supabase!")
            return true
        } catch {
            print("❌ DEBUG: Failed to connect to Supabase: \(error)")
            return false
        }
        #else
        print("⚠️ DEBUG: Supabase SDK not available")
        return false
        #endif
    }
    
    // MARK: - Check Tables Exist
    func checkTablesExist() async {
        print("🔍 DEBUG: Checking if tables exist...")
        
        #if canImport(Supabase)
        if isDemoMode { return }
        let tables = ["users", "transactions", "categories", "user_balance"]
        
        for table in tables {
            do {
                let _: [Any] = try await client
                    .from(table)
                    .select()
                    .limit(1)
                    .execute()
                    .value
                
                print("✅ DEBUG: Table '\(table)' exists")
            } catch {
                print("❌ DEBUG: Table '\(table)' does not exist or is not accessible: \(error)")
            }
        }
        #else
        print("⚠️ DEBUG: Supabase SDK not available")
        #endif
    }
}
