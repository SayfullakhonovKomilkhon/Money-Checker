//
//  GoalsView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct GoalsView: View {
    @StateObject private var viewModel = GoalsViewModel()
    @State private var selectedGoal: (any GoalProtocol)?
    @State private var showAddGoal = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            Group {
                if !viewModel.isAuthenticated {
                    // Состояние для неавторизованного пользователя
                    VStack(spacing: 24) {
                        Spacer()
                        
                        Image(systemName: "target")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        VStack(spacing: 12) {
                            Text("Финансовые цели")
                                .font(.title2)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)
                            
                            Text("Войдите в аккаунт, чтобы создавать и отслеживать свои финансовые цели")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Button(action: {
                            // Переход к настройкам для входа
                        }) {
                            HStack {
                                Image(systemName: "person.circle")
                                Text("Войти в аккаунт")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 32)
                        
                        Spacer()
                    }
                    .padding()
                } else if viewModel.isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                        
                        Text("Загрузка целей...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack(spacing: 0) {
                        // Сегментированный контрол
                        Picker("Тип", selection: $selectedTab) {
                            Text("Цели").tag(0)
                            Text("Планы").tag(1)
                            Text("Накопления").tag(2)
                            Text("Долги").tag(3)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        // Контент в зависимости от выбранной вкладки
                        TabView(selection: $selectedTab) {
                            goalsList.tag(0)
                            plannedExpensesList.tag(1)
                            savingsList.tag(2)
                            debtsList.tag(3)
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    }
                    .refreshable {
                        await viewModel.refreshData()
                    }
                }
            }
            .navigationTitle("Цели")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.isAuthenticated {
                        Button(action: { showAddGoal = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(isPresented: $showAddGoal) {
            AddGoalView { newGoal in
                Task {
                    await viewModel.refreshData()
                }
            }
        }
        .task {
            await viewModel.loadDataIfNeeded()
        }
    }
    
    private var goalsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if viewModel.allGoals.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "target")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("Пока нет целей")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Добавьте свою первую цель")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(viewModel.allGoals, id: \.id) { goal in
                        GoalCard(goal: goal) {
                            selectedGoal = goal
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
    }
    
    private var plannedExpensesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if viewModel.plannedExpenses.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("Пока нет запланированных трат")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Добавьте планируемые расходы")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(viewModel.plannedExpenses) { expense in
                        PlannedExpenseCard(expense: expense)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
    }
    
    private var savingsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if viewModel.savings.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "banknote")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("Пока нет накоплений")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Начните копить деньги")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(viewModel.savings) { saving in
                        SavingCard(saving: saving)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
    }
    
    private var debtsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if viewModel.debts.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "creditcard")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("Пока нет долгов")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Это хорошая новость!")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(viewModel.debts) { debt in
                        DebtCard(debt: debt)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Supporting Views
struct GoalCard: View {
    let goal: any GoalProtocol
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 16) {
                // Заголовок и прогресс
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.title)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("\(goal.progressPercentage)% завершено")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // Иконка статуса
                    Image(systemName: goal.isCompleted ? "checkmark.circle.fill" : "target")
                        .font(.title2)
                        .foregroundColor(goal.isCompleted ? .green : .blue)
                }
                
                // Прогресс бар
                ProgressView(value: goal.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: goal.isCompleted ? .green : .blue))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                // Финансовая информация
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Текущая сумма")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(goal.formattedCurrentAmount)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Цель")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(goal.formattedTargetAmount)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
                
                // Дата и остаток
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Срок")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(goal.formattedDueDate)
                            .font(.caption2)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    if !goal.isCompleted {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Осталось")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(goal.formattedRemainingAmount)
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(.orange)
                        }
                    }
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Дней")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("\(goal.daysRemaining)")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(goal.daysRemaining < 30 ? .red : .primary)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PlannedExpenseCard: View {
    let expense: PlannedExpense
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка
            Image(systemName: "calendar.circle.fill")
                .font(.title2)
                .foregroundColor(expense.isUpcoming ? .orange : .gray)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(expense.formattedDate)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if expense.isUpcoming {
                    Text("Через \(expense.daysUntil) дней")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(expense.formattedAmount)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                if expense.notificationEnabled {
                    Image(systemName: "bell.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct SavingCard: View {
    let saving: Saving
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка типа накопления
            Image(systemName: "banknote.fill")
                .font(.title2)
                .foregroundColor(.green)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(saving.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(saving.savingTypeDisplayName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(saving.formattedCreatedAt)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(saving.formattedAmount)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct DebtCard: View {
    let debt: Debt
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка статуса долга
            Image(systemName: debt.isOverdue ? "exclamationmark.triangle.fill" : "creditcard.fill")
                .font(.title2)
                .foregroundColor(debt.isOverdue ? .red : .blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(debt.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(debt.debtStatusDisplayName)
                    .font(.subheadline)
                    .foregroundColor(statusColor(for: debt.status))
                
                Text("До \(debt.formattedDueDate)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if debt.daysUntilDue > 0 {
                    Text("Осталось \(debt.daysUntilDue) дней")
                        .font(.caption)
                        .foregroundColor(debt.daysUntilDue < 7 ? .red : .orange)
                } else if debt.isOverdue {
                    Text("Просрочено")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            Spacer()
            
            Text(debt.formattedAmount)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(debt.isOverdue ? .red : .primary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private func statusColor(for status: String) -> Color {
        switch status.lowercased() {
        case "paid": return .green
        case "overdue": return .red
        case "partial": return .orange
        default: return .secondary
        }
    }
}

#Preview {
    GoalsView()
} 

