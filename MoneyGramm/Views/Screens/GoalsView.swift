import SwiftUI

struct GoalsView: View {
    @StateObject private var viewModel = GoalsViewModel()
    @State private var selectedGoal: Goal?
    @State private var selectedSavingsGoal: SavingsGoal?
    @State private var selectedExpense: PlannedExpense?
    @State private var selectedDebt: Debt?
    @State private var showAddTypePicker = false
    @State private var showAddGoal = false
    @State private var showAddSavings = false
    @State private var showAddPlannedExpense = false
    @State private var showAddDebt = false
    @State private var selectedTab = 0
    @State private var appeared = false
    
    private let tabs = ["Цели", "Планы", "Накопления", "Долги"]
    
    var body: some View {
        Group {
            if !viewModel.isAuthenticated {
                unauthenticatedView
            } else if viewModel.isLoading {
                loadingView
            } else {
                mainContent
            }
        }
        .sheet(isPresented: $showAddTypePicker) {
            AddGoalTypePicker(
                onSelectGoal: { showAddGoal = true },
                onSelectSavings: { showAddSavings = true },
                onSelectPlannedExpense: { showAddPlannedExpense = true },
                onSelectDebt: { showAddDebt = true }
            )
        }
        .sheet(isPresented: $showAddGoal) {
            AddGoalView { _ in
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(isPresented: $showAddSavings) {
            AddSavingsGoalView {
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(isPresented: $showAddPlannedExpense) {
            AddPlannedExpenseView {
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(isPresented: $showAddDebt) {
            AddDebtView {
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(item: $selectedGoal) { goal in
            GoalDetailView(goal: goal) {
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(item: $selectedSavingsGoal) { sg in
            SavingsGoalDetailView(savingsGoal: sg) {
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(item: $selectedExpense) { expense in
            PlannedExpenseDetailView(expense: expense) {
                Task { await viewModel.refreshData() }
            }
        }
        .sheet(item: $selectedDebt) { debt in
            DebtDetailView(debt: debt) {
                Task { await viewModel.refreshData() }
            }
        }
        .task {
            await viewModel.loadDataIfNeeded()
        }
    }
    
    // MARK: - Main Content
    
    private var mainContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                headerRow
                summaryCard
                tabSelector
                tabContent
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .refreshable { await viewModel.refreshData() }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) { appeared = true }
        }
    }
    
    // MARK: - Header
    
    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("ФИНАНСОВЫЕ ЦЕЛИ")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)
                    .tracking(1.5)
                Text("Ваш прогресс")
                    .font(.title2.weight(.bold))
            }
            Spacer()
            Button(action: { showAddTypePicker = true }) {
                ZStack {
                    Circle()
                        .fill(AppTheme.primaryGradient)
                        .frame(width: 46, height: 46)
                        .shadow(color: AppTheme.income.opacity(0.3), radius: 8)
                    Image(systemName: "plus")
                        .font(.body.weight(.bold))
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    // MARK: - Summary Card
    
    private var summaryCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "0F2027"), Color(hex: "203A43"), Color(hex: "2C5364")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Circle()
                .fill(AppTheme.income.opacity(0.06))
                .frame(width: 160, height: 160)
                .offset(x: 80, y: -40)
            
            VStack(spacing: 14) {
                HStack(spacing: 0) {
                    summaryItem(
                        icon: "target",
                        value: "\(viewModel.goals.count)",
                        label: "Цели",
                        color: AppTheme.accent
                    )
                    
                    Rectangle().fill(.white.opacity(0.08)).frame(width: 1, height: 44)
                    
                    summaryItem(
                        icon: "banknote",
                        value: "\(viewModel.savingsGoals.count)",
                        label: "Накопления",
                        color: AppTheme.income
                    )
                    
                    Rectangle().fill(.white.opacity(0.08)).frame(width: 1, height: 44)
                    
                    summaryItem(
                        icon: "creditcard",
                        value: "\(viewModel.debts.count)",
                        label: "Долги",
                        color: AppTheme.warm
                    )
                }
                
                let allGoalItems = viewModel.allGoals
                if !allGoalItems.isEmpty {
                    let avgProgress = allGoalItems.reduce(0.0) { $0 + $1.progress } / Double(allGoalItems.count)
                    
                    VStack(spacing: 6) {
                        HStack {
                            Text("Общий прогресс")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.5))
                            Spacer()
                            Text("\(Int(avgProgress * 100))%")
                                .font(.caption.weight(.bold))
                                .foregroundColor(AppTheme.teal)
                        }
                        
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(.white.opacity(0.1))
                                    .frame(height: 6)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            colors: [AppTheme.teal, AppTheme.income],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(geo.size.width * avgProgress, 0), height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
            .padding(22)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "2C5364").opacity(0.4), radius: 20, x: 0, y: 10)
    }
    
    private func summaryItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 30, height: 30)
                Image(systemName: icon).font(.caption2.weight(.bold)).foregroundColor(color)
            }
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundColor(.white)
            Text(label)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Tab Selector
    
    private var tabSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            selectedTab = index
                        }
                    } label: {
                        Text(tabs[index])
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(selectedTab == index ? .white : .secondary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                Group {
                                    if selectedTab == index {
                                        Capsule().fill(AppTheme.accentGradient)
                                            .shadow(color: AppTheme.accent.opacity(0.3), radius: 6, y: 3)
                                    } else {
                                        Capsule().fill(Color(.systemGray6))
                                    }
                                }
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Tab Content
    
    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case 0: goalsList
        case 1: plannedExpensesList
        case 2: savingsList
        case 3: debtsList
        default: goalsList
        }
    }
    
    private var goalsList: some View {
        VStack(spacing: 14) {
            if viewModel.goals.isEmpty && viewModel.savingsGoals.isEmpty {
                emptyState(icon: "target", title: "Пока нет целей", subtitle: "Нажмите + чтобы добавить первую цель")
            } else {
                ForEach(viewModel.goals) { goal in
                    GoalCard(goal: goal) { selectedGoal = goal }
                }
                ForEach(viewModel.savingsGoals) { sg in
                    GoalsSavingsCard(savingsGoal: sg) { selectedSavingsGoal = sg }
                }
            }
        }
    }
    
    private var plannedExpensesList: some View {
        VStack(spacing: 14) {
            if viewModel.plannedExpenses.isEmpty {
                emptyState(icon: "calendar.badge.clock", title: "Нет запланированных трат", subtitle: "Планируйте крупные расходы заранее")
            } else {
                ForEach(viewModel.plannedExpenses) { expense in
                    PlannedExpenseCard(expense: expense) { selectedExpense = expense }
                }
            }
        }
    }
    
    private var savingsList: some View {
        VStack(spacing: 14) {
            if viewModel.savings.isEmpty {
                emptyState(icon: "banknote", title: "Нет накоплений", subtitle: "Начните откладывать уже сегодня")
            } else {
                ForEach(viewModel.savings) { saving in
                    SavingCard(saving: saving)
                }
            }
        }
    }
    
    private var debtsList: some View {
        VStack(spacing: 14) {
            if viewModel.debts.isEmpty {
                emptyState(icon: "checkmark.seal.fill", title: "Нет долгов", subtitle: "Отлично! Так держать!")
            } else {
                ForEach(viewModel.debts) { debt in
                    DebtCard(debt: debt) { selectedDebt = debt }
                }
            }
        }
    }
    
    private func emptyState(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), style: StrokeStyle(lineWidth: 6, dash: [8, 6]))
                    .frame(width: 80, height: 80)
                Image(systemName: icon)
                    .font(.system(size: 30))
                    .foregroundStyle(AppTheme.primaryGradient)
            }
            Text(title)
                .font(.subheadline.weight(.medium))
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    // MARK: - Other States
    
    private var unauthenticatedView: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle().fill(AppTheme.primaryGradient.opacity(0.15)).frame(width: 110, height: 110)
                Image(systemName: "target")
                    .font(.system(size: 50)).foregroundStyle(AppTheme.primaryGradient)
            }
            VStack(spacing: 10) {
                Text("Финансовые цели").font(.title.weight(.bold))
                Text("Войдите, чтобы создавать и отслеживать цели")
                    .font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
            }
            AccentButton("Войти в аккаунт", icon: "person.circle") { }
                .padding(.horizontal, 40)
            Spacer()
        }
        .padding()
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5).tint(AppTheme.income)
            Text("Загрузка целей...")
                .font(.subheadline).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Goal Card

struct GoalCard: View {
    let goal: Goal
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.title)
                            .font(.headline.weight(.bold))
                            .foregroundColor(.primary)
                        Text("\(goal.progressPercentage)% завершено")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(goal.isCompleted ? AppTheme.income.opacity(0.15) : AppTheme.accent.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: goal.isCompleted ? "checkmark.circle.fill" : "target")
                            .font(.body.weight(.semibold))
                            .foregroundColor(goal.isCompleted ? AppTheme.income : AppTheme.accent)
                    }
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(Color(.systemGray5))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(goal.isCompleted ? AppTheme.primaryGradient : AppTheme.accentGradient)
                            .frame(width: max(geo.size.width * goal.progress, 0), height: 8)
                    }
                }
                .frame(height: 8)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Текущая").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(goal.currentAmount))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.teal)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Цель").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(goal.targetAmount))
                            .font(.subheadline.weight(.semibold))
                    }
                }
                
                HStack {
                    Label(goal.formattedDueDate, systemImage: "calendar")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    if !goal.isCompleted {
                        Text("\(goal.daysRemaining) дн.")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(goal.daysRemaining < 30 ? AppTheme.expense : AppTheme.teal)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule().fill(goal.daysRemaining < 30 ? AppTheme.expense.opacity(0.1) : AppTheme.teal.opacity(0.1))
                            )
                    } else {
                        Text("Выполнено")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(AppTheme.income)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.income.opacity(0.1)))
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Savings Goal Card (Goals Tab)

struct GoalsSavingsCard: View {
    let savingsGoal: SavingsGoal
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(savingsGoal.title)
                            .font(.headline.weight(.bold))
                            .foregroundColor(.primary)
                        Text("\(savingsGoal.progressPercentage)% накоплено")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(AppTheme.income.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "leaf.fill")
                            .font(.body.weight(.semibold))
                            .foregroundColor(AppTheme.income)
                    }
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(Color(.systemGray5))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.primaryGradient)
                            .frame(width: max(geo.size.width * savingsGoal.progress, 0), height: 8)
                    }
                }
                .frame(height: 8)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Накоплено").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(savingsGoal.currentAmount))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.teal)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Цель").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(savingsGoal.targetAmount))
                            .font(.subheadline.weight(.semibold))
                    }
                }
                
                HStack {
                    Label(savingsGoal.formattedDueDate, systemImage: "calendar")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(MoneyFormatter.shared.format(savingsGoal.monthlyContribution) + "/мес")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(AppTheme.income)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(AppTheme.income.opacity(0.1)))
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Planned Expense Card

struct PlannedExpenseCard: View {
    let expense: PlannedExpense
    let onTap: () -> Void
    
    private var accentColor: Color {
        expense.isPaid ? AppTheme.income : (expense.isUpcoming ? AppTheme.warm : AppTheme.expense)
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(expense.title)
                            .font(.headline.weight(.bold))
                            .foregroundColor(.primary)
                        Text(expense.isPaid ? "Оплачено" : (expense.isUpcoming ? "Предстоящий расход" : "Срок прошёл"))
                            .font(.caption)
                            .foregroundColor(accentColor)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(accentColor.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: expense.isPaid ? "checkmark.circle.fill" : (expense.isUpcoming ? "calendar.badge.clock" : "calendar.badge.exclamationmark"))
                            .font(.body.weight(.semibold))
                            .foregroundColor(accentColor)
                    }
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(Color(.systemGray5))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(accentColor.gradient)
                            .frame(width: max(geo.size.width * expense.progress, 0), height: 8)
                            .animation(.easeInOut(duration: 0.4), value: expense.progress)
                    }
                }
                .frame(height: 8)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Оплачено").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(expense.paidAmount))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(accentColor)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Всего").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(expense.amount))
                            .font(.subheadline.weight(.semibold))
                    }
                }
                
                HStack {
                    Label(expense.formattedDate, systemImage: "calendar")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    
                    Text(expense.isPaid ? "Оплачено" : (expense.isUpcoming ? "через \(expense.daysUntil) дн." : "Просрочено"))
                        .font(.caption2.weight(.bold))
                        .foregroundColor(accentColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(accentColor.opacity(0.1)))
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Saving Card

struct SavingCard: View {
    let saving: Saving
    
    var body: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(saving.title)
                        .font(.headline.weight(.bold))
                        .foregroundColor(.primary)
                    Text(saving.savingTypeDisplayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(AppTheme.income.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: "banknote.fill")
                        .font(.body.weight(.semibold))
                        .foregroundColor(AppTheme.income)
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Сумма").font(.caption2).foregroundColor(.secondary)
                    Text(MoneyFormatter.shared.format(saving.amount))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.income)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Дата").font(.caption2).foregroundColor(.secondary)
                    Text(saving.formattedCreatedAt)
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
}

// MARK: - Debt Card

struct DebtCard: View {
    let debt: Debt
    let onTap: () -> Void
    
    private var accentColor: Color {
        if debt.isPaid { return AppTheme.income }
        if debt.isOverdue { return AppTheme.expense }
        if debt.paidAmount > 0 { return AppTheme.warm }
        return AppTheme.accent
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(debt.title)
                            .font(.headline.weight(.bold))
                            .foregroundColor(.primary)
                        Text(debt.debtStatusDisplayName)
                            .font(.caption)
                            .foregroundColor(accentColor)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(accentColor.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: debt.isPaid ? "checkmark.circle.fill" : (debt.isOverdue ? "exclamationmark.triangle.fill" : "creditcard.fill"))
                            .font(.body.weight(.semibold))
                            .foregroundColor(accentColor)
                    }
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(Color(.systemGray5))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(accentColor.gradient)
                            .frame(width: max(geo.size.width * debt.progress, 0), height: 8)
                            .animation(.easeInOut(duration: 0.4), value: debt.progress)
                    }
                }
                .frame(height: 8)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Оплачено").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(debt.paidAmount))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(accentColor)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Сумма долга").font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(debt.amount))
                            .font(.subheadline.weight(.semibold))
                    }
                }
                
                HStack {
                    Label(debt.formattedDueDate, systemImage: "calendar")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    
                    if debt.isPaid {
                        Text("Погашен")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(AppTheme.income)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.income.opacity(0.1)))
                    } else if debt.isOverdue {
                        Text("Просрочено")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(AppTheme.expense)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppTheme.expense.opacity(0.1)))
                    } else {
                        Text("\(debt.daysUntilDue) дн.")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(debt.daysUntilDue < 7 ? AppTheme.expense : AppTheme.teal)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule().fill((debt.daysUntilDue < 7 ? AppTheme.expense : AppTheme.teal).opacity(0.1))
                            )
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    GoalsView()
}
