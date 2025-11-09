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
    
    private init() {
        #if canImport(Supabase)
        self.client = SupabaseClient(
            supabaseURL: URL(string: Config.supabaseURL)!,
            supabaseKey: Config.supabaseAnonKey
        )
        Task { await checkAuthStatus() }
        #else
        // Демо-режим без Supabase
        loadDemoUser()
        #endif
    }
    
    // Метод для проверки, находится ли пользователь в демо-режиме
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
        
        // Сначала тестируем подключение к Supabase
        let isConnected = await testSupabaseConnection()
        if !isConnected {
            print("❌ DEBUG: Cannot connect to Supabase, using demo mode")
            loadDemoUser()
            isAuthenticated = false
            return
        }
        
        // Проверяем существование таблиц
        await checkTablesExist()
        
        do {
            print("🌐 DEBUG: Attempting to get session...")
            let session = try await client.auth.session
            let authUser = session.user
            
            print("👤 DEBUG: Auth user ID: \(authUser.id)")
            
            // Получаем профиль пользователя из таблицы users
            print("📋 DEBUG: Fetching user profile from users table...")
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
                print("⚠️ DEBUG: No user profile found, creating new one...")
                // Создаем профиль пользователя если его нет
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
            print("❌ DEBUG: Auth check failed: \(error)")
            // Для демонстрации загружаем демо-пользователя
            print("🔄 DEBUG: Loading demo user...")
            loadDemoUser()
            isAuthenticated = false
        }
        #else
        print("⚠️ DEBUG: Supabase SDK not available, loading demo user")
        loadDemoUser()
        isAuthenticated = false
        #endif
    }
    
    private func loadDemoUser() {
        // Создаем демо-пользователя для тестирования
        let demoUserId = UUID(uuidString: "79594d62-5472-4d5a-8743-86788f8b8b8b")!
        currentUser = User(
            id: demoUserId,
            fullName: "Demo User",
            avatarUrl: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
        isAuthenticated = false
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
        // Демо-режим: загружаем демо-пользователя
        loadDemoUser()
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
        // Демо-данные для текущего пользователя
        return UserBalance(
            id: UUID(),
            userId: currentUser?.id ?? UUID(),
            balance: 2500.0,
            currency: "USD",
            updatedAt: Date()
        )
        #endif
    }
    
    func updateUserBalance(_ balance: Double) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Balance updated to \(balance) for user \(currentUser?.id ?? UUID())")
        #endif
    }
    
    // MARK: - Transactions
    func fetchTransactions() async -> [Transaction] {
        #if canImport(Supabase)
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
        // Демо-данные транзакций для текущего пользователя
        let userId = currentUser?.id ?? UUID()
        return [
            Transaction(
                id: UUID(),
                userId: userId,
                categoryId: UUID(),
                amount: 1200.0,
                description: "Monthly salary",
                transactionDate: Date().addingTimeInterval(-86400 * 7),
                transactionType: .income,
                inputMethod: .manual,
                createdAt: Date().addingTimeInterval(-86400 * 7)
            ),
            Transaction(
                id: UUID(),
                userId: userId,
                categoryId: UUID(),
                amount: 85.50,
                description: "Grocery shopping",
                transactionDate: Date().addingTimeInterval(-86400 * 2),
                transactionType: .expense,
                inputMethod: .manual,
                createdAt: Date().addingTimeInterval(-86400 * 2)
            ),
            Transaction(
                id: UUID(),
                userId: userId,
                categoryId: UUID(),
                amount: 45.00,
                description: "Gas station",
                transactionDate: Date().addingTimeInterval(-86400),
                transactionType: .expense,
                inputMethod: .manual,
                createdAt: Date().addingTimeInterval(-86400)
            ),
            Transaction(
                id: UUID(),
                userId: userId,
                categoryId: UUID(),
                amount: 200.0,
                description: "Web development project",
                transactionDate: Date(),
                transactionType: .income,
                inputMethod: .manual,
                createdAt: Date()
            )
        ]
        #endif
    }
    
    func addTransaction(_ transaction: Transaction) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Transaction added for user \(currentUser?.id ?? UUID()) - \(transaction.description) (\(transaction.amount))")
        #endif
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Transaction updated for user \(currentUser?.id ?? UUID()) - \(transaction.description) (\(transaction.amount))")
        #endif
    }
    
    func deleteTransaction(_ transactionId: UUID) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        try await client
            .from("transactions")
            .delete()
            .eq("id", value: transactionId)
            .eq("user_id", value: user.id) // Проверяем, что транзакция принадлежит пользователю
            .execute()
        #else
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Transaction deleted for user \(currentUser?.id ?? UUID()) - \(transactionId)")
        #endif
    }
    
    // MARK: - Goals
    func fetchGoals() async -> [Goal] {
        #if canImport(Supabase)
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
        // Демо-данные целей для текущего пользователя
        let userId = currentUser?.id ?? UUID()
        return [
            Goal(
                id: UUID(),
                userId: userId,
                title: "Vacation Fund",
                targetAmount: 5000.0,
                currentAmount: 3200.0,
                dueDate: "2024-12-31"
            ),
            Goal(
                id: UUID(),
                userId: userId,
                title: "New Laptop",
                targetAmount: 1500.0,
                currentAmount: 800.0,
                dueDate: "2024-11-15"
            )
        ]
        #endif
    }
    
    func addGoal(_ goal: Goal) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        // Создаем цель с user_id текущего пользователя
        let userGoal = Goal(
            id: goal.id,
            userId: user.id,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentAmount: goal.currentAmount,
            dueDate: goal.dueDate
        )
        
        try await client
            .from("goals")
            .insert(userGoal)
            .execute()
        #else
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Goal added for user \(currentUser?.id ?? UUID()) - \(goal.title) (\(goal.targetAmount))")
        #endif
    }
    
    func updateGoal(_ goal: Goal) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        // Проверяем, что цель принадлежит текущему пользователю
        let userGoal = Goal(
            id: goal.id,
            userId: user.id,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentAmount: goal.currentAmount,
            dueDate: goal.dueDate
        )
        
        try await client
            .from("goals")
            .update(userGoal)
            .eq("id", value: goal.id)
            .eq("user_id", value: user.id) // Дополнительная проверка безопасности
            .execute()
        #else
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Goal updated for user \(currentUser?.id ?? UUID()) - \(goal.title) (\(goal.currentAmount)/\(goal.targetAmount))")
        #endif
    }
    
    func deleteGoal(_ goalId: UUID) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        try await client
            .from("goals")
            .delete()
            .eq("id", value: goalId)
            .eq("user_id", value: user.id) // Проверяем, что цель принадлежит пользователю
            .execute()
        #else
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Goal deleted for user \(currentUser?.id ?? UUID()) - \(goalId)")
        #endif
    }
    
    // MARK: - Savings
    func fetchSavings() async -> [SavingsGoal] {
        #if canImport(Supabase)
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
        // Демо-данные сбережений для текущего пользователя
        let userId = currentUser?.id ?? UUID()
        return [
            SavingsGoal(
                id: UUID(),
                userId: userId,
                title: "Emergency Fund",
                targetAmount: 10000.0,
                currentAmount: 6500.0,
                monthlyContribution: 500.0,
                deadline: Date().addingTimeInterval(86400 * 180),
                category: "Emergency",
                createdAt: Date().addingTimeInterval(-86400 * 60)
            ),
            SavingsGoal(
                id: UUID(),
                userId: userId,
                title: "Investment Portfolio",
                targetAmount: 25000.0,
                currentAmount: 12000.0,
                monthlyContribution: 1000.0,
                deadline: Date().addingTimeInterval(86400 * 365),
                category: "Investment",
                createdAt: Date().addingTimeInterval(-86400 * 90)
            )
        ]
        #endif
    }
    
    func addSavingsGoal(_ savings: SavingsGoal) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Savings goal added for user \(currentUser?.id ?? UUID()) - \(savings.title) (\(savings.targetAmount))")
        #endif
    }
    
    func updateSavingsGoal(_ savings: SavingsGoal) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Savings goal updated for user \(currentUser?.id ?? UUID()) - \(savings.title) (\(savings.currentAmount)/\(savings.targetAmount))")
        #endif
    }
    
    func deleteSavingsGoal(_ savingsId: UUID) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        try await client
            .from("savings_goals")
            .delete()
            .eq("id", value: savingsId)
            .eq("user_id", value: user.id) // Проверяем, что цель сбережений принадлежит пользователю
            .execute()
        #else
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Savings goal deleted for user \(currentUser?.id ?? UUID()) - \(savingsId)")
        #endif
    }
    
    // MARK: - Categories
    func fetchCategories() async -> [Category] {
        #if canImport(Supabase)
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
        // Демо-данные категорий для текущего пользователя
        let userId = currentUser?.id ?? UUID()
        return [
            Category(
                id: UUID(),
                userId: userId,
                name: "Salary",
                icon: "dollarsign.circle",
                color: "blue",
                createdAt: Date()
            ),
            Category(
                id: UUID(),
                userId: userId,
                name: "Food",
                icon: "cart",
                color: "green",
                createdAt: Date()
            ),
            Category(
                id: UUID(),
                userId: userId,
                name: "Transport",
                icon: "car",
                color: "orange",
                createdAt: Date()
            ),
            Category(
                id: UUID(),
                userId: userId,
                name: "Entertainment",
                icon: "gamecontroller",
                color: "purple",
                createdAt: Date()
            ),
            Category(
                id: UUID(),
                userId: userId,
                name: "Shopping",
                icon: "bag",
                color: "pink",
                createdAt: Date()
            ),
            Category(
                id: UUID(),
                userId: userId,
                name: "Bills",
                icon: "doc.text",
                color: "red",
                createdAt: Date()
            )
        ]
        #endif
    }
    
    func addCategory(_ category: Category) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Category added for user \(currentUser?.id ?? UUID()) - \(category.name)")
        #endif
    }
    
    func updateCategory(_ category: Category) async throws {
        #if canImport(Supabase)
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
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Category updated for user \(currentUser?.id ?? UUID()) - \(category.name)")
        #endif
    }
    
    func deleteCategory(_ categoryId: UUID) async throws {
        #if canImport(Supabase)
        guard let user = currentUser else { return }
        
        try await client
            .from("categories")
            .delete()
            .eq("id", value: categoryId)
            .eq("user_id", value: user.id) // Проверяем, что категория принадлежит пользователю
            .execute()
        #else
        // В демо-режиме просто выводим в консоль
        print("Demo mode: Category deleted for user \(currentUser?.id ?? UUID()) - \(categoryId)")
        #endif
    }
    
    // MARK: - Transactions with Categories (Join)
    func fetchTransactionsWithCategories() async -> [TransactionWithCategory] {
        print("🔍 DEBUG: Starting fetchTransactionsWithCategories")
        
        #if canImport(Supabase)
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
        print("⚠️ DEBUG: Supabase SDK not available, using demo data")
        // Демо-данные транзакций с категориями для текущего пользователя
        let userId = currentUser?.id ?? UUID()
        return [
            TransactionWithCategory(
                id: UUID(),
                userId: userId,
                amount: 1200.0,
                description: "Monthly salary",
                transactionDate: Date().addingTimeInterval(-86400 * 7),
                transactionType: .income,
                category: Category(
                    id: UUID(),
                    userId: userId,
                    name: "Salary",
                    icon: "dollarsign.circle",
                    color: "#4CAF50",
                    createdAt: Date()
                )
            ),
            TransactionWithCategory(
                id: UUID(),
                userId: userId,
                amount: 85.50,
                description: "Grocery shopping",
                transactionDate: Date().addingTimeInterval(-86400 * 2),
                transactionType: .expense,
                category: Category(
                    id: UUID(),
                    userId: userId,
                    name: "Food",
                    icon: "cart",
                    color: "#F44336",
                    createdAt: Date()
                )
            ),
            TransactionWithCategory(
                id: UUID(),
                userId: userId,
                amount: 45.00,
                description: "Gas station",
                transactionDate: Date().addingTimeInterval(-86400),
                transactionType: .expense,
                category: Category(
                    id: UUID(),
                    userId: userId,
                    name: "Transport",
                    icon: "car",
                    color: "#9C27B0",
                    createdAt: Date()
                )
            ),
            TransactionWithCategory(
                id: UUID(),
                userId: userId,
                amount: 200.0,
                description: "Web development project",
                transactionDate: Date(),
                transactionType: .income,
                category: Category(
                    id: UUID(),
                    userId: userId,
                    name: "Freelance",
                    icon: "laptopcomputer",
                    color: "#2196F3",
                    createdAt: Date()
                )
            )
        ]
        #endif
    }
    
    // MARK: - Test Connection
    func testSupabaseConnection() async -> Bool {
        print("🔍 DEBUG: Testing Supabase connection...")
        
        #if canImport(Supabase)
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
