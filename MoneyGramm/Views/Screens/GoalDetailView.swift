import SwiftUI

struct GoalDetailView: View {
    let goal: Goal
    let onUpdate: () -> Void
    
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var addAmount = ""
    @State private var showDeleteConfirm = false
    @State private var isUpdating = false
    @FocusState private var amountFocused: Bool
    
    private var remaining: Double {
        max(goal.targetAmount - goal.currentAmount, 0)
    }
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    progressHero
                    amountSection
                    if !goal.isCompleted {
                        addFundsCard
                    }
                    infoCards
                    deleteButton
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(goal.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
            .alert("Удалить цель?", isPresented: $showDeleteConfirm) {
                Button("Удалить", role: .destructive) {
                    Task {
                        try? await supabaseManager.deleteGoal(goal.id)
                        onUpdate()
                        dismiss()
                    }
                }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Эта цель будет удалена безвозвратно")
            }
        }
    }
    
    private var progressHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: goal.isCompleted
                            ? [Color(hex: "0D5016"), Color(hex: "1B8A2A")]
                            : [Color(hex: "0F2027"), Color(hex: "203A43"), Color(hex: "2C5364")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Circle()
                .fill(AppTheme.income.opacity(0.05))
                .frame(width: 200, height: 200)
                .offset(x: 90, y: -60)
            
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.1), lineWidth: 12)
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .trim(from: 0, to: min(goal.progress, 1.0))
                        .stroke(
                            LinearGradient(
                                colors: goal.isCompleted ? [.green, .mint] : [AppTheme.teal, AppTheme.income],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.6), value: goal.progress)
                    
                    VStack(spacing: 2) {
                        if goal.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.title.weight(.bold))
                                .foregroundColor(.green)
                        } else {
                            Text("\(goal.progressPercentage)%")
                                .font(.title.weight(.bold))
                                .foregroundColor(.white)
                        }
                        Text(goal.isCompleted ? "готово" : "прогресс")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                
                if goal.isCompleted {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Цель достигнута!")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.green)
                    }
                } else {
                    Text("Осталось: \(MoneyFormatter.shared.format(remaining))")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(28)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "2C5364").opacity(0.4), radius: 20, x: 0, y: 10)
    }
    
    private var amountSection: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("Накоплено")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(goal.currentAmount))
                    .font(.title3.weight(.bold))
                    .foregroundColor(AppTheme.teal)
            }
            .frame(maxWidth: .infinity)
            
            Rectangle()
                .fill(Color(.systemGray4))
                .frame(width: 1, height: 40)
            
            VStack(spacing: 4) {
                Text("Цель")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(goal.targetAmount))
                    .font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var addFundsCard: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(AppTheme.income)
                Text("Пополнить цель")
                    .font(.headline.weight(.semibold))
                Spacer()
            }
            
            HStack(spacing: 12) {
                TextField("Сумма", text: $addAmount)
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.systemGray6))
                    )
                
                Button {
                    Task { await addFunds() }
                } label: {
                    Group {
                        if isUpdating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Добавить")
                        }
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(addAmount.isEmpty || isUpdating ? Color.gray : AppTheme.income)
                    )
                }
                .disabled(addAmount.isEmpty || isUpdating)
            }
            
            quickAmountButtons
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var quickAmountButtons: some View {
        let quickAmounts = suggestedAmounts(for: remaining)
        return HStack(spacing: 8) {
            ForEach(quickAmounts, id: \.self) { amount in
                Button {
                    addAmount = String(format: "%.0f", amount)
                } label: {
                    Text(MoneyFormatter.shared.formatShort(amount))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.income)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(AppTheme.income.opacity(0.1))
                        )
                }
            }
            
            Button {
                addAmount = String(format: "%.0f", remaining)
            } label: {
                Text("Всё")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(AppTheme.income)
                    )
            }
        }
    }
    
    private var infoCards: some View {
        VStack(spacing: 12) {
            infoRow(icon: "calendar", label: "Срок", value: goal.formattedDueDate, color: AppTheme.accent)
            
            if !goal.isCompleted {
                infoRow(
                    icon: "clock",
                    label: "Осталось дней",
                    value: goal.daysRemaining > 0 ? "\(goal.daysRemaining) дн." : "Срок истёк",
                    color: goal.daysRemaining < 30 ? AppTheme.expense : AppTheme.teal
                )
                
                if goal.daysRemaining > 0 {
                    let daily = remaining / Double(max(goal.daysRemaining, 1))
                    infoRow(
                        icon: "chart.line.uptrend.xyaxis",
                        label: "Нужно в день",
                        value: MoneyFormatter.shared.format(daily),
                        color: AppTheme.warm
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
    
    private func infoRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundColor(color)
            }
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline.weight(.semibold))
        }
    }
    
    private var deleteButton: some View {
        Button {
            showDeleteConfirm = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Удалить цель")
            }
            .font(.subheadline.weight(.medium))
            .foregroundColor(AppTheme.expense)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(AppTheme.expense.opacity(0.08))
            )
        }
    }
    
    private func addFunds() async {
        guard let amount = Double(addAmount.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else { return }
        
        isUpdating = true
        defer { isUpdating = false }
        
        let newAmount = min(goal.currentAmount + amount, goal.targetAmount)
        let updated = Goal(
            id: goal.id,
            userId: goal.userId,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentAmount: newAmount,
            dueDate: goal.formattedDueDate
        )
        
        do {
            try await supabaseManager.updateGoal(updated)
            addAmount = ""
            amountFocused = false
            onUpdate()
            dismiss()
        } catch {
            print("Error updating goal: \(error)")
        }
    }
}

// MARK: - Savings Goal Detail View

struct SavingsGoalDetailView: View {
    let savingsGoal: SavingsGoal
    let onUpdate: () -> Void
    
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var addAmount = ""
    @State private var showDeleteConfirm = false
    @State private var isUpdating = false
    @FocusState private var amountFocused: Bool
    
    private var remaining: Double {
        max(savingsGoal.targetAmount - savingsGoal.currentAmount, 0)
    }
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    progressCard
                    amountSection
                    if !savingsGoal.isCompleted {
                        addFundsCard
                    }
                    detailsCard
                    deleteButton
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(savingsGoal.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
            .alert("Удалить накопление?", isPresented: $showDeleteConfirm) {
                Button("Удалить", role: .destructive) {
                    Task {
                        try? await supabaseManager.deleteSavingsGoal(savingsGoal.id)
                        onUpdate()
                        dismiss()
                    }
                }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Это накопление будет удалено безвозвратно")
            }
        }
    }
    
    private var progressCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: savingsGoal.isCompleted
                            ? [Color(hex: "0D5016"), Color(hex: "1B8A2A")]
                            : [Color(hex: "0F2027"), Color(hex: "203A43"), Color(hex: "2C5364")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.1), lineWidth: 10)
                        .frame(width: 100, height: 100)
                    Circle()
                        .trim(from: 0, to: min(savingsGoal.progress, 1.0))
                        .stroke(
                            LinearGradient(
                                colors: savingsGoal.isCompleted ? [.green, .mint] : [AppTheme.teal, AppTheme.income],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.6), value: savingsGoal.progress)
                    
                    VStack(spacing: 2) {
                        if savingsGoal.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.green)
                        } else {
                            Text("\(savingsGoal.progressPercentage)%")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                
                if savingsGoal.isCompleted {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Цель достигнута!")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.green)
                    }
                } else {
                    Text("Осталось: \(MoneyFormatter.shared.format(remaining))")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(24)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "2C5364").opacity(0.4), radius: 20, x: 0, y: 10)
    }
    
    private var amountSection: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("Накоплено")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(savingsGoal.currentAmount))
                    .font(.title3.weight(.bold))
                    .foregroundColor(AppTheme.teal)
            }
            .frame(maxWidth: .infinity)
            
            Rectangle()
                .fill(Color(.systemGray4))
                .frame(width: 1, height: 40)
            
            VStack(spacing: 4) {
                Text("Цель")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(savingsGoal.targetAmount))
                    .font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var addFundsCard: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(AppTheme.income)
                Text("Пополнить накопление")
                    .font(.headline.weight(.semibold))
                Spacer()
            }
            
            HStack(spacing: 12) {
                TextField("Сумма", text: $addAmount)
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.systemGray6))
                    )
                
                Button {
                    Task { await addFunds() }
                } label: {
                    Group {
                        if isUpdating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Добавить")
                        }
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(addAmount.isEmpty || isUpdating ? Color.gray : AppTheme.income)
                    )
                }
                .disabled(addAmount.isEmpty || isUpdating)
            }
            
            let quickAmounts = suggestedAmounts(for: remaining)
            HStack(spacing: 8) {
                ForEach(quickAmounts, id: \.self) { amount in
                    Button {
                        addAmount = String(format: "%.0f", amount)
                    } label: {
                        Text(MoneyFormatter.shared.formatShort(amount))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.income)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(AppTheme.income.opacity(0.1))
                            )
                    }
                }
                
                Button {
                    addAmount = String(format: "%.0f", remaining)
                } label: {
                    Text("Всё")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(AppTheme.income)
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
    
    private var detailsCard: some View {
        VStack(spacing: 12) {
            detailRow(icon: "calendar", label: "Срок", value: savingsGoal.formattedDueDate, color: AppTheme.accent)
            detailRow(icon: "clock", label: "Осталось дней", value: "\(max(savingsGoal.daysRemaining, 0)) дн.", color: AppTheme.warm)
            detailRow(icon: "arrow.up.circle.fill", label: "Ежемесячный взнос", value: MoneyFormatter.shared.format(savingsGoal.monthlyContribution), color: AppTheme.income)
            detailRow(icon: "tag", label: "Категория", value: savingsGoal.category, color: AppTheme.teal)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var deleteButton: some View {
        Button {
            showDeleteConfirm = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Удалить накопление")
            }
            .font(.subheadline.weight(.medium))
            .foregroundColor(AppTheme.expense)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(AppTheme.expense.opacity(0.08))
            )
        }
    }
    
    private func detailRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundColor(color)
            }
            Text(label).font(.subheadline).foregroundColor(.secondary)
            Spacer()
            Text(value).font(.subheadline.weight(.semibold))
        }
    }
    
    private func addFunds() async {
        guard let amount = Double(addAmount.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else { return }
        
        isUpdating = true
        defer { isUpdating = false }
        
        let newAmount = min(savingsGoal.currentAmount + amount, savingsGoal.targetAmount)
        let updated = SavingsGoal(
            id: savingsGoal.id,
            userId: savingsGoal.userId,
            title: savingsGoal.title,
            targetAmount: savingsGoal.targetAmount,
            currentAmount: newAmount,
            monthlyContribution: savingsGoal.monthlyContribution,
            deadline: savingsGoal.deadline,
            category: savingsGoal.category,
            createdAt: savingsGoal.createdAt
        )
        
        do {
            try await supabaseManager.updateSavingsGoal(updated)
            addAmount = ""
            amountFocused = false
            onUpdate()
            dismiss()
        } catch {
            print("Error updating savings goal: \(error)")
        }
    }
}

// MARK: - Planned Expense Detail View

struct PlannedExpenseDetailView: View {
    let expense: PlannedExpense
    let onUpdate: () -> Void
    
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var addAmount = ""
    @State private var showDeleteConfirm = false
    @State private var isUpdating = false
    @FocusState private var amountFocused: Bool
    
    private var remaining: Double {
        expense.remainingAmount
    }
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    heroCard
                    amountSection
                    if !expense.isPaid {
                        addPaymentCard
                    }
                    detailsCard
                    deleteButton
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(expense.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
            .alert("Удалить расход?", isPresented: $showDeleteConfirm) {
                Button("Удалить", role: .destructive) {
                    Task {
                        try? await supabaseManager.deletePlannedExpense(expense.id)
                        onUpdate()
                        dismiss()
                    }
                }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Запланированный расход будет удалён безвозвратно")
            }
        }
    }
    
    private var heroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: expense.isPaid
                            ? [Color(hex: "0D5016"), Color(hex: "1B8A2A")]
                            : [Color(hex: "2D1B69"), Color(hex: "6C5CE7")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.1), lineWidth: 10)
                        .frame(width: 100, height: 100)
                    Circle()
                        .trim(from: 0, to: expense.progress)
                        .stroke(
                            LinearGradient(
                                colors: expense.isPaid ? [.green, .mint] : [.purple.opacity(0.7), .white],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.6), value: expense.progress)
                    
                    VStack(spacing: 2) {
                        if expense.isPaid {
                            Image(systemName: "checkmark")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.green)
                        } else {
                            Text("\(expense.progressPercentage)%")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                
                if expense.isPaid {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Полностью оплачено!")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.green)
                    }
                } else {
                    Text("Осталось: \(MoneyFormatter.shared.format(remaining))")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(24)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "6C5CE7").opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    private var amountSection: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("Оплачено")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(expense.paidAmount))
                    .font(.title3.weight(.bold))
                    .foregroundColor(AppTheme.teal)
            }
            .frame(maxWidth: .infinity)
            
            Rectangle()
                .fill(Color(.systemGray4))
                .frame(width: 1, height: 40)
            
            VStack(spacing: 4) {
                Text("Всего")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(expense.amount))
                    .font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var addPaymentCard: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "banknote.fill")
                    .foregroundColor(Color(hex: "6C5CE7"))
                Text("Внести оплату")
                    .font(.headline.weight(.semibold))
                Spacer()
            }
            
            HStack(spacing: 12) {
                TextField("Сумма", text: $addAmount)
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.systemGray6))
                    )
                
                Button {
                    Task { await addPayment() }
                } label: {
                    Group {
                        if isUpdating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Оплатить")
                        }
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(addAmount.isEmpty || isUpdating ? Color.gray : Color(hex: "6C5CE7"))
                    )
                }
                .disabled(addAmount.isEmpty || isUpdating)
            }
            
            let quickAmounts = suggestedAmounts(for: remaining)
            HStack(spacing: 8) {
                ForEach(quickAmounts, id: \.self) { amount in
                    Button {
                        addAmount = String(format: "%.0f", amount)
                    } label: {
                        Text(MoneyFormatter.shared.formatShort(amount))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(Color(hex: "6C5CE7"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: "6C5CE7").opacity(0.1))
                            )
                    }
                }
                
                Button {
                    addAmount = String(format: "%.0f", remaining)
                } label: {
                    Text("Всё")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: "6C5CE7"))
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
    
    private var detailsCard: some View {
        VStack(spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.accent.opacity(0.12)).frame(width: 36, height: 36)
                    Image(systemName: "calendar").font(.caption.weight(.bold)).foregroundColor(AppTheme.accent)
                }
                Text("Дата").font(.subheadline).foregroundColor(.secondary)
                Spacer()
                Text(expense.formattedDate).font(.subheadline.weight(.semibold))
            }
            
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.warm.opacity(0.12)).frame(width: 36, height: 36)
                    Image(systemName: "clock").font(.caption.weight(.bold)).foregroundColor(AppTheme.warm)
                }
                Text("Дней до оплаты").font(.subheadline).foregroundColor(.secondary)
                Spacer()
                Text(expense.isUpcoming ? "\(expense.daysUntil) дн." : "Срок прошёл")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(expense.isUpcoming ? .primary : AppTheme.expense)
            }
            
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.teal.opacity(0.12)).frame(width: 36, height: 36)
                    Image(systemName: expense.notificationEnabled ? "bell.fill" : "bell.slash").font(.caption.weight(.bold)).foregroundColor(AppTheme.teal)
                }
                Text("Уведомление").font(.subheadline).foregroundColor(.secondary)
                Spacer()
                Text(expense.notificationEnabled ? "Включено" : "Выключено").font(.subheadline.weight(.semibold))
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var deleteButton: some View {
        Button {
            showDeleteConfirm = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Удалить расход")
            }
            .font(.subheadline.weight(.medium))
            .foregroundColor(AppTheme.expense)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(AppTheme.expense.opacity(0.08))
            )
        }
    }
    
    private func addPayment() async {
        guard let amount = Double(addAmount.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else { return }
        
        isUpdating = true
        defer { isUpdating = false }
        
        let newPaid = min(expense.paidAmount + amount, expense.amount)
        let updated = PlannedExpense(
            id: expense.id,
            userId: expense.userId,
            title: expense.title,
            amount: expense.amount,
            paidAmount: newPaid,
            date: expense.date,
            notificationEnabled: expense.notificationEnabled
        )
        
        do {
            try await supabaseManager.updatePlannedExpense(updated)
            addAmount = ""
            amountFocused = false
            onUpdate()
            dismiss()
        } catch {
            print("Error updating planned expense: \(error)")
        }
    }
}

// MARK: - Debt Detail View

struct DebtDetailView: View {
    let debt: Debt
    let onUpdate: () -> Void
    
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var addAmount = ""
    @State private var showDeleteConfirm = false
    @State private var isUpdating = false
    @FocusState private var amountFocused: Bool
    
    private var remaining: Double {
        debt.remainingAmount
    }
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    heroCard
                    amountSection
                    if !debt.isPaid {
                        addPaymentCard
                    }
                    detailsCard
                    deleteButton
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(debt.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
            .alert("Удалить долг?", isPresented: $showDeleteConfirm) {
                Button("Удалить", role: .destructive) {
                    Task {
                        try? await supabaseManager.deleteDebt(debt.id)
                        onUpdate()
                        dismiss()
                    }
                }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Этот долг будет удалён безвозвратно")
            }
        }
    }
    
    private var heroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: debt.isPaid
                            ? [Color(hex: "0D5016"), Color(hex: "1B8A2A")]
                            : debt.isOverdue
                                ? [Color(hex: "CB2D3E"), Color(hex: "EF473A")]
                                : [Color(hex: "0F2027"), Color(hex: "203A43"), Color(hex: "2C5364")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.1), lineWidth: 10)
                        .frame(width: 100, height: 100)
                    Circle()
                        .trim(from: 0, to: debt.progress)
                        .stroke(
                            LinearGradient(
                                colors: debt.isPaid
                                    ? [.green, .mint]
                                    : debt.isOverdue
                                        ? [.orange, .red]
                                        : [AppTheme.teal, AppTheme.income],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.6), value: debt.progress)
                    
                    VStack(spacing: 2) {
                        if debt.isPaid {
                            Image(systemName: "checkmark")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.green)
                        } else {
                            Text("\(debt.progressPercentage)%")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)
                        }
                        if !debt.isPaid {
                            Text("оплачено")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                
                if debt.isPaid {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Долг погашен!")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.green)
                    }
                } else {
                    VStack(spacing: 4) {
                        Text("Осталось: \(MoneyFormatter.shared.format(remaining))")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(debt.debtStatusDisplayName)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(.white.opacity(0.15)))
                    }
                }
            }
            .padding(24)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: (debt.isOverdue ? Color(hex: "EF473A") : Color(hex: "2C5364")).opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    private var amountSection: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("Оплачено")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(debt.paidAmount))
                    .font(.title3.weight(.bold))
                    .foregroundColor(AppTheme.teal)
            }
            .frame(maxWidth: .infinity)
            
            Rectangle()
                .fill(Color(.systemGray4))
                .frame(width: 1, height: 40)
            
            VStack(spacing: 4) {
                Text("Сумма долга")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(MoneyFormatter.shared.format(debt.amount))
                    .font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var addPaymentCard: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "banknote.fill")
                    .foregroundColor(AppTheme.income)
                Text("Внести оплату")
                    .font(.headline.weight(.semibold))
                Spacer()
            }
            
            HStack(spacing: 12) {
                TextField("Сумма", text: $addAmount)
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.systemGray6))
                    )
                
                Button {
                    Task { await addPayment() }
                } label: {
                    Group {
                        if isUpdating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Оплатить")
                        }
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(addAmount.isEmpty || isUpdating ? Color.gray : AppTheme.income)
                    )
                }
                .disabled(addAmount.isEmpty || isUpdating)
            }
            
            let quickAmounts = suggestedAmounts(for: remaining)
            HStack(spacing: 8) {
                ForEach(quickAmounts, id: \.self) { amount in
                    Button {
                        addAmount = String(format: "%.0f", amount)
                    } label: {
                        Text(MoneyFormatter.shared.formatShort(amount))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.income)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(AppTheme.income.opacity(0.1))
                            )
                    }
                }
                
                Button {
                    addAmount = String(format: "%.0f", remaining)
                } label: {
                    Text("Всё")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(AppTheme.income)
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
    
    private var detailsCard: some View {
        VStack(spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.accent.opacity(0.12)).frame(width: 36, height: 36)
                    Image(systemName: "calendar").font(.caption.weight(.bold)).foregroundColor(AppTheme.accent)
                }
                Text("Срок оплаты").font(.subheadline).foregroundColor(.secondary)
                Spacer()
                Text(debt.formattedDueDate).font(.subheadline.weight(.semibold))
            }
            
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.warm.opacity(0.12)).frame(width: 36, height: 36)
                    Image(systemName: "clock").font(.caption.weight(.bold)).foregroundColor(AppTheme.warm)
                }
                Text("Дней до оплаты").font(.subheadline).foregroundColor(.secondary)
                Spacer()
                Text(debt.isOverdue ? "Просрочено" : "\(debt.daysUntilDue) дн.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(debt.isOverdue ? AppTheme.expense : .primary)
            }
            
            if !debt.isPaid && debt.daysUntilDue > 0 {
                let daily = remaining / Double(max(debt.daysUntilDue, 1))
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10).fill(AppTheme.teal.opacity(0.12)).frame(width: 36, height: 36)
                        Image(systemName: "chart.line.uptrend.xyaxis").font(.caption.weight(.bold)).foregroundColor(AppTheme.teal)
                    }
                    Text("Нужно в день").font(.subheadline).foregroundColor(.secondary)
                    Spacer()
                    Text(MoneyFormatter.shared.format(daily)).font(.subheadline.weight(.semibold))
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
    
    private var deleteButton: some View {
        Button {
            showDeleteConfirm = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Удалить долг")
            }
            .font(.subheadline.weight(.medium))
            .foregroundColor(AppTheme.expense)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(AppTheme.expense.opacity(0.08))
            )
        }
    }
    
    private func addPayment() async {
        guard let amount = Double(addAmount.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else { return }
        
        isUpdating = true
        defer { isUpdating = false }
        
        var updated = debt
        updated.paidAmount = min(debt.paidAmount + amount, debt.amount)
        updated.status = updated.autoStatus
        
        do {
            try await supabaseManager.updateDebt(updated)
            addAmount = ""
            amountFocused = false
            onUpdate()
            dismiss()
        } catch {
            print("Error updating debt: \(error)")
        }
    }
}

// MARK: - Helper functions

func suggestedAmounts(for remaining: Double) -> [Double] {
    if remaining <= 0 { return [] }
    
    var amounts: [Double] = []
    let quarter = (remaining * 0.25).rounded()
    let half = (remaining * 0.5).rounded()
    
    if quarter > 0 && quarter != half {
        amounts.append(quarter)
    }
    if half > 0 && half != remaining {
        amounts.append(half)
    }
    
    return amounts
}

extension MoneyFormatter {
    func formatShort(_ amount: Double) -> String {
        if amount >= 1_000_000 {
            return String(format: "%.1fM", amount / 1_000_000)
        } else if amount >= 1_000 {
            return String(format: "%.0fK", amount / 1_000)
        }
        return format(amount)
    }
}
