import SwiftUI
import Charts

struct AnalyticsView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var userBalance: UserBalance?
    @State private var transactions: [TransactionWithCategory] = []
    @State private var chartData: [DailyData] = []
    @State private var goals: [Goal] = []
    @State private var savingsGoals: [SavingsGoal] = []
    @State private var plannedExpenses: [PlannedExpense] = []
    @State private var debts: [Debt] = []
    @State private var selectedPeriod: AnalyticsPeriod = .week
    @State private var isAuthenticated = false
    @State private var hasLoaded = false
    @State private var appeared = false
    
    var body: some View {
        Group {
            if !isAuthenticated {
                unauthenticatedView
            } else {
                mainContent
            }
        }
        .onReceive(supabaseManager.$isAuthenticated) { auth in
            isAuthenticated = auth || supabaseManager.isDemoMode
            if isAuthenticated && !hasLoaded {
                hasLoaded = true
                Task { await loadAnalyticsData() }
            }
        }
        .task {
            isAuthenticated = supabaseManager.isAuthenticated || supabaseManager.isDemoMode
            if isAuthenticated && !hasLoaded {
                hasLoaded = true
                await loadAnalyticsData()
            }
        }
    }
    
    // MARK: - Main Content
    
    private var mainContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                headerRow
                balanceHeroCard
                periodPicker
                incomeExpenseChart
                categoryBreakdown
                topTransactionsCard
                goalsProgressCard
                debtsOverviewCard
                plannedExpensesCard
                statsGrid
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .refreshable { await loadAnalyticsData() }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) { appeared = true }
        }
    }
    
    // MARK: - Header
    
    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("АНАЛИТИКА")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)
                    .tracking(1.5)
                Text("Ваши финансы")
                    .font(.title2.weight(.bold))
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(AppTheme.accentGradient)
                    .frame(width: 46, height: 46)
                    .shadow(color: AppTheme.accent.opacity(0.3), radius: 8)
                Image(systemName: "chart.bar.xaxis.ascending")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - Balance Hero Card
    
    private var balanceHeroCard: some View {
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
                .fill(AppTheme.accent.opacity(0.06))
                .frame(width: 180, height: 180)
                .offset(x: 90, y: -50)
            
            Circle()
                .fill(AppTheme.teal.opacity(0.05))
                .frame(width: 140, height: 140)
                .offset(x: -100, y: 60)
            
            VStack(spacing: 16) {
                Text("ТЕКУЩИЙ БАЛАНС")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.white.opacity(0.5))
                    .tracking(1.5)
                
                Text(userBalance?.formattedAmount ?? MoneyFormatter.shared.format(0))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .scaleEffect(appeared ? 1 : 0.85)
                    .opacity(appeared ? 1 : 0)
                
                Divider().background(.white.opacity(0.1))
                
                HStack(spacing: 0) {
                    miniStat(icon: "arrow.up.right", label: "Доходы", value: totalIncomeAmount, color: AppTheme.income)
                    Rectangle().fill(.white.opacity(0.08)).frame(width: 1, height: 36)
                    miniStat(icon: "arrow.down.right", label: "Расходы", value: totalExpenseAmount, color: AppTheme.expense)
                    Rectangle().fill(.white.opacity(0.08)).frame(width: 1, height: 36)
                    miniStat(icon: "plusminus", label: "Разница", value: abs(netAmount), color: netAmount >= 0 ? AppTheme.income : AppTheme.expense)
                }
            }
            .padding(22)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "2C5364").opacity(0.4), radius: 20, x: 0, y: 10)
    }
    
    private func miniStat(icon: String, label: String, value: Double, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 28, height: 28)
                Image(systemName: icon).font(.caption2.weight(.bold)).foregroundColor(color)
            }
            Text(label).font(.caption2).foregroundColor(.white.opacity(0.45))
            Text(MoneyFormatter.shared.format(value))
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Period Picker
    
    private var periodPicker: some View {
        HStack(spacing: 8) {
            ForEach(AnalyticsPeriod.allCases) { period in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selectedPeriod = period
                    }
                    Task { await loadChartData() }
                } label: {
                    Text(period.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(selectedPeriod == period ? .white : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if selectedPeriod == period {
                                    Capsule().fill(AppTheme.accentGradient)
                                        .shadow(color: AppTheme.accent.opacity(0.3), radius: 6, y: 3)
                                } else {
                                    Capsule().fill(Color(.systemGray6))
                                }
                            }
                        )
                }
            }
        }
    }
    
    // MARK: - Chart
    
    private var incomeExpenseChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Доходы и расходы")
            
            if chartData.isEmpty || chartData.allSatisfy({ $0.income == 0 && $0.expenses == 0 }) {
                emptyChartPlaceholder(icon: "chart.bar", text: "Нет данных за период")
            } else {
                Chart {
                    ForEach(chartData) { data in
                        BarMark(
                            x: .value("Дата", data.date, unit: .day),
                            y: .value("Доход", data.income)
                        )
                        .foregroundStyle(AppTheme.income.gradient)
                        .cornerRadius(4)
                        .position(by: .value("Type", "income"))
                        
                        BarMark(
                            x: .value("Дата", data.date, unit: .day),
                            y: .value("Расход", data.expenses)
                        )
                        .foregroundStyle(AppTheme.expense.gradient)
                        .cornerRadius(4)
                        .position(by: .value("Type", "expense"))
                    }
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color(.systemGray4))
                        AxisValueLabel()
                            .font(.caption2)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: xAxisStride, count: xAxisStrideCount)) { _ in
                        AxisValueLabel(format: xAxisLabelFormat)
                            .font(.caption2)
                    }
                }
                
                HStack(spacing: 24) {
                    LegendDot(color: AppTheme.income, label: "Доходы")
                    LegendDot(color: AppTheme.expense, label: "Расходы")
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    // MARK: - Category Breakdown
    
    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Расходы по категориям")
            
            if categoryStats.isEmpty {
                emptyChartPlaceholder(icon: "chart.pie", text: "Нет расходов за период")
            } else {
                Chart(categoryStats.prefix(6), id: \.name) { stat in
                    SectorMark(
                        angle: .value("Сумма", stat.amount),
                        innerRadius: .ratio(0.6),
                        angularInset: 2
                    )
                    .foregroundStyle(stat.color.gradient)
                    .cornerRadius(4)
                }
                .frame(height: 180)
                
                VStack(spacing: 10) {
                    ForEach(categoryStats.prefix(6), id: \.name) { stat in
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(stat.color.opacity(0.12))
                                    .frame(width: 38, height: 38)
                                Image(systemName: stat.icon)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(stat.color)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(stat.name)
                                        .font(.subheadline.weight(.medium))
                                    Spacer()
                                    Text(MoneyFormatter.shared.format(stat.amount))
                                        .font(.subheadline.weight(.bold))
                                }
                                
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(Color(.systemGray5))
                                            .frame(height: 5)
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(stat.color.gradient)
                                            .frame(width: max(geo.size.width * stat.percentage, 4), height: 5)
                                    }
                                }
                                .frame(height: 5)
                            }
                            
                            Text("\(Int(stat.percentage * 100))%")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.secondary)
                                .frame(width: 36, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    // MARK: - Top Transactions
    
    private var topTransactionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Крупные операции")
            
            let topExpenses = filteredTransactions
                .sorted { $0.amount > $1.amount }
                .prefix(5)
            
            if topExpenses.isEmpty {
                emptyChartPlaceholder(icon: "list.bullet.rectangle", text: "Нет транзакций за период")
            } else {
                ForEach(Array(topExpenses)) { tx in
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(tx.category.colorValue.opacity(0.12))
                                .frame(width: 40, height: 40)
                            Image(systemName: tx.category.icon)
                                .font(.caption.weight(.bold))
                                .foregroundColor(tx.category.colorValue)
                        }
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text(tx.description)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                            Text(tx.category.name)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 3) {
                            Text("\(tx.transactionType == .income ? "+" : "-")\(MoneyFormatter.shared.format(tx.amount))")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(tx.transactionType == .income ? AppTheme.income : AppTheme.expense)
                            Text(tx.shortDate)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if tx.id != topExpenses.last?.id {
                        Divider()
                    }
                }
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    // MARK: - Goals Progress
    
    private var goalsProgressCard: some View {
        let allGoalItems = goals + savingsGoals.map { sg in
            Goal(id: sg.id, userId: sg.userId, title: sg.title, targetAmount: sg.targetAmount, currentAmount: sg.currentAmount, dueDate: sg.formattedDueDate)
        }
        
        return VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Прогресс целей")
            
            if allGoalItems.isEmpty {
                emptyChartPlaceholder(icon: "target", text: "Нет активных целей")
            } else {
                let totalTarget = allGoalItems.reduce(0.0) { $0 + $1.targetAmount }
                let totalCurrent = allGoalItems.reduce(0.0) { $0 + $1.currentAmount }
                let avgProgress = totalTarget > 0 ? totalCurrent / totalTarget : 0
                
                HStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 10)
                            .frame(width: 90, height: 90)
                        Circle()
                            .trim(from: 0, to: min(avgProgress, 1.0))
                            .stroke(
                                LinearGradient(colors: [AppTheme.teal, AppTheme.income], startPoint: .topLeading, endPoint: .bottomTrailing),
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .frame(width: 90, height: 90)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 1) {
                            Text("\(Int(avgProgress * 100))%")
                                .font(.title3.weight(.bold))
                            Text("общий")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        goalStatRow(label: "Всего целей", value: "\(allGoalItems.count)", color: AppTheme.accent)
                        goalStatRow(label: "Достигнуто", value: "\(allGoalItems.filter { $0.isCompleted }.count)", color: AppTheme.income)
                        goalStatRow(label: "Накоплено", value: MoneyFormatter.shared.format(totalCurrent), color: AppTheme.teal)
                        goalStatRow(label: "Осталось", value: MoneyFormatter.shared.format(max(totalTarget - totalCurrent, 0)), color: AppTheme.warm)
                    }
                }
                
                Divider().padding(.vertical, 4)
                
                ForEach(allGoalItems) { goal in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .stroke(Color(.systemGray5), lineWidth: 3)
                                .frame(width: 32, height: 32)
                            Circle()
                                .trim(from: 0, to: min(goal.progress, 1.0))
                                .stroke(goal.isCompleted ? AppTheme.income : AppTheme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                .frame(width: 32, height: 32)
                                .rotationEffect(.degrees(-90))
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(goal.title)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                            Text("\(MoneyFormatter.shared.format(goal.currentAmount)) из \(MoneyFormatter.shared.format(goal.targetAmount))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text("\(goal.progressPercentage)%")
                            .font(.caption.weight(.bold))
                            .foregroundColor(goal.isCompleted ? AppTheme.income : AppTheme.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule().fill((goal.isCompleted ? AppTheme.income : AppTheme.accent).opacity(0.1))
                            )
                    }
                }
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    private func goalStatRow(label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.caption.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
    
    // MARK: - Debts Overview
    
    private var debtsOverviewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Долги и обязательства")
            
            if debts.isEmpty {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(AppTheme.income.opacity(0.12)).frame(width: 46, height: 46)
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title3).foregroundColor(AppTheme.income)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Нет долгов")
                            .font(.subheadline.weight(.semibold))
                        Text("Отлично! У вас нет задолженностей")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } else {
                let totalDebt = debts.reduce(0.0) { $0 + $1.amount }
                let overdueCount = debts.filter { $0.isOverdue }.count
                let paidCount = debts.filter { $0.status.lowercased() == "paid" }.count
                
                HStack(spacing: 0) {
                    debtStatBox(icon: "creditcard.fill", value: MoneyFormatter.shared.format(totalDebt), label: "Общий долг", color: AppTheme.expense)
                    Rectangle().fill(Color(.systemGray5)).frame(width: 1, height: 50)
                    debtStatBox(icon: "exclamationmark.triangle.fill", value: "\(overdueCount)", label: "Просрочено", color: AppTheme.warm)
                    Rectangle().fill(Color(.systemGray5)).frame(width: 1, height: 50)
                    debtStatBox(icon: "checkmark.circle.fill", value: "\(paidCount)", label: "Оплачено", color: AppTheme.income)
                }
                
                Divider().padding(.vertical, 4)
                
                ForEach(debts) { debt in
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill((debt.isOverdue ? AppTheme.expense : AppTheme.accent).opacity(0.12))
                                .frame(width: 36, height: 36)
                            Image(systemName: debt.isOverdue ? "exclamationmark.triangle.fill" : "creditcard")
                                .font(.caption.weight(.bold))
                                .foregroundColor(debt.isOverdue ? AppTheme.expense : AppTheme.accent)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(debt.title)
                                .font(.subheadline.weight(.medium))
                            HStack(spacing: 6) {
                                Text("До \(debt.formattedDueDate)")
                                    .font(.caption2).foregroundColor(.secondary)
                                Text(debt.debtStatusDisplayName)
                                    .font(.caption2.weight(.medium))
                                    .foregroundColor(debtStatusColor(debt.status))
                            }
                        }
                        
                        Spacer()
                        
                        Text(MoneyFormatter.shared.format(debt.amount))
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(debt.isOverdue ? AppTheme.expense : .primary)
                    }
                }
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    private func debtStatBox(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.caption.weight(.bold)).foregroundColor(color)
            Text(value)
                .font(.subheadline.weight(.bold))
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func debtStatusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "paid": return AppTheme.income
        case "overdue": return AppTheme.expense
        case "partial": return AppTheme.warm
        default: return .secondary
        }
    }
    
    // MARK: - Planned Expenses
    
    private var plannedExpensesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Предстоящие расходы")
            
            let upcoming = plannedExpenses
                .filter { $0.isUpcoming }
                .sorted { $0.daysUntil < $1.daysUntil }
            
            if upcoming.isEmpty {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(AppTheme.teal.opacity(0.12)).frame(width: 46, height: 46)
                        Image(systemName: "calendar.badge.checkmark")
                            .font(.title3).foregroundColor(AppTheme.teal)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Нет предстоящих расходов")
                            .font(.subheadline.weight(.semibold))
                        Text("Все запланированные расходы выполнены")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } else {
                let totalPlanned = upcoming.reduce(0.0) { $0 + $1.amount }
                
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Сумма предстоящих")
                            .font(.caption2).foregroundColor(.secondary)
                        Text(MoneyFormatter.shared.format(totalPlanned))
                            .font(.title3.weight(.bold))
                            .foregroundColor(AppTheme.warm)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Количество")
                            .font(.caption2).foregroundColor(.secondary)
                        Text("\(upcoming.count)")
                            .font(.title3.weight(.bold))
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AppTheme.warm.opacity(0.06))
                )
                
                ForEach(upcoming) { expense in
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(AppTheme.warm.opacity(0.12))
                                .frame(width: 36, height: 36)
                            Image(systemName: "calendar.circle")
                                .font(.caption.weight(.bold))
                                .foregroundColor(AppTheme.warm)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(expense.title)
                                .font(.subheadline.weight(.medium))
                            HStack(spacing: 6) {
                                Text(expense.formattedDate)
                                    .font(.caption2).foregroundColor(.secondary)
                                Text("через \(expense.daysUntil) дн.")
                                    .font(.caption2.weight(.medium))
                                    .foregroundColor(expense.daysUntil < 7 ? AppTheme.expense : AppTheme.warm)
                            }
                        }
                        
                        Spacer()
                        
                        Text(MoneyFormatter.shared.format(expense.amount))
                            .font(.subheadline.weight(.bold))
                    }
                }
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    // MARK: - Stats Grid
    
    private var statsGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Общая статистика")
            
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                statTile(icon: "calendar", title: "Ср. расход/день", value: MoneyFormatter.shared.format(averageDailyExpenses), color: AppTheme.accent)
                statTile(icon: "flame.fill", title: "Макс. расход", value: MoneyFormatter.shared.format(maxExpense), color: AppTheme.expense)
                statTile(icon: "arrow.left.arrow.right", title: "Транзакций", value: "\(transactionCount)", color: AppTheme.teal)
                statTile(
                    icon: netAmount >= 0 ? "arrow.up.circle.fill" : "arrow.down.circle.fill",
                    title: netAmount >= 0 ? "Экономия" : "Перерасход",
                    value: MoneyFormatter.shared.format(abs(netAmount)),
                    color: netAmount >= 0 ? AppTheme.income : AppTheme.expense
                )
                statTile(icon: "target", title: "Целей", value: "\(goals.count + savingsGoals.count)", color: AppTheme.accent)
                statTile(icon: "creditcard", title: "Долгов", value: "\(debts.count)", color: debts.isEmpty ? AppTheme.income : AppTheme.expense)
            }
        }
        .padding(20)
        .background(analyticsCardBg)
    }
    
    private func statTile(icon: String, title: String, value: String, color: Color) -> some View {
        VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundColor(color)
            }
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    // MARK: - Helpers
    
    private var analyticsCardBg: some View {
        RoundedRectangle(cornerRadius: AppTheme.cardRadius)
            .fill(Color(.systemBackground))
            .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
    }
    
    private func emptyChartPlaceholder(icon: String, text: String) -> some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), style: StrokeStyle(lineWidth: 6, dash: [8, 6]))
                    .frame(width: 70, height: 70)
                Image(systemName: icon)
                    .font(.system(size: 26))
                    .foregroundStyle(AppTheme.accentGradient)
            }
            Text(text)
                .font(.subheadline).foregroundColor(.secondary)
        }
        .frame(height: 140)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Unauthenticated
    
    private var unauthenticatedView: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle().fill(AppTheme.accentGradient.opacity(0.15)).frame(width: 110, height: 110)
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 50)).foregroundStyle(AppTheme.accentGradient)
            }
            VStack(spacing: 10) {
                Text("Аналитика").font(.title.weight(.bold))
                Text("Войдите, чтобы просмотреть аналитику")
                    .font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
            }
            AccentButton("Войти в аккаунт", icon: "person.circle") { }
                .padding(.horizontal, 40)
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Chart Axis Config
    
    private var xAxisStride: Calendar.Component {
        switch selectedPeriod {
        case .week: return .day
        case .month: return .weekOfYear
        case .quarter: return .month
        }
    }
    
    private var xAxisStrideCount: Int { 1 }
    
    private var xAxisLabelFormat: Date.FormatStyle {
        switch selectedPeriod {
        case .week: return .dateTime.day()
        case .month: return .dateTime.day()
        case .quarter: return .dateTime.month(.abbreviated)
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredTransactions: [TransactionWithCategory] {
        let calendar = Calendar.current
        let endDate = calendar.startOfDay(for: Date()).addingTimeInterval(86400)
        let startDate = calendar.startOfDay(for: calendar.date(byAdding: .day, value: -selectedPeriod.dayCount, to: Date()) ?? Date())
        return transactions.filter { tx in
            tx.transactionDate >= startDate && tx.transactionDate <= endDate
        }
    }
    
    private var totalIncomeAmount: Double {
        filteredTransactions.filter { $0.transactionType == .income }.reduce(0) { $0 + $1.amount }
    }
    
    private var totalExpenseAmount: Double {
        filteredTransactions.filter { $0.transactionType == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    private var netAmount: Double { totalIncomeAmount - totalExpenseAmount }
    
    private var averageDailyExpenses: Double {
        guard !chartData.isEmpty else { return 0 }
        let total = chartData.reduce(0) { $0 + $1.expenses }
        let days = Double(max(chartData.count, 1))
        return total / days
    }
    
    private var maxExpense: Double { chartData.map(\.expenses).max() ?? 0 }
    private var transactionCount: Int { filteredTransactions.count }
    
    private var categoryStats: [CategoryStat] {
        let expenses = filteredTransactions.filter { $0.transactionType == .expense }
        let totalExp = expenses.reduce(0) { $0 + $1.amount }
        guard totalExp > 0 else { return [] }
        
        var grouped: [String: (amount: Double, icon: String, color: Color)] = [:]
        for tx in expenses {
            let name = tx.category.name
            let existing = grouped[name] ?? (0, tx.category.icon, tx.category.colorValue)
            grouped[name] = (existing.amount + tx.amount, existing.icon, existing.color)
        }
        
        return grouped.map { CategoryStat(name: $0.key, amount: $0.value.amount, icon: $0.value.icon, color: $0.value.color, percentage: $0.value.amount / totalExp) }
            .sorted { $0.amount > $1.amount }
    }
    
    // MARK: - Data Loading
    
    private func loadAnalyticsData() async {
        async let balanceResult = supabaseManager.fetchUserBalance()
        async let txResult = supabaseManager.fetchTransactionsWithCategories()
        async let goalsResult = supabaseManager.fetchGoals()
        async let savingsResult = supabaseManager.fetchSavings()
        async let plannedResult = supabaseManager.fetchPlannedExpenses()
        async let debtsResult = supabaseManager.fetchDebts()
        
        userBalance = await balanceResult
        transactions = await txResult
        goals = await goalsResult
        savingsGoals = await savingsResult
        plannedExpenses = await plannedResult
        debts = await debtsResult
        
        await loadChartData()
    }
    
    private func loadChartData() async {
        let allTx = await supabaseManager.fetchTransactions()
        
        let calendar = Calendar.current
        let endDate = calendar.startOfDay(for: Date())
        let rawStart = calendar.date(byAdding: .day, value: -selectedPeriod.dayCount, to: endDate) ?? endDate
        let startDate = calendar.startOfDay(for: rawStart)
        
        var dailyData: [Date: (income: Double, expenses: Double, count: Int)] = [:]
        var currentDate = startDate
        while currentDate <= endDate {
            dailyData[currentDate] = (0, 0, 0)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? endDate.addingTimeInterval(1)
        }
        
        let totalInc = allTx.filter { $0.transactionType == .income }.reduce(0) { $0 + $1.amount }
        let totalExp = allTx.filter { $0.transactionType == .expense }.reduce(0) { $0 + $1.amount }
        let balanceAmount = totalInc - totalExp
        
        for tx in allTx {
            let txDate = calendar.startOfDay(for: tx.transactionDate)
            if txDate >= startDate && txDate <= endDate, dailyData[txDate] != nil {
                if tx.transactionType == .income {
                    dailyData[txDate]?.income += tx.amount
                } else {
                    dailyData[txDate]?.expenses += tx.amount
                }
                dailyData[txDate]?.count += 1
            }
        }
        
        var result: [DailyData] = []
        currentDate = startDate
        while currentDate <= endDate {
            let d = dailyData[currentDate] ?? (0, 0, 0)
            result.append(DailyData(date: currentDate, income: d.income, expenses: d.expenses, balance: balanceAmount, transactionCount: d.count))
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? endDate.addingTimeInterval(1)
        }
        chartData = result
    }
}

// MARK: - Supporting Types

struct CategoryStat {
    let name: String
    let amount: Double
    let icon: String
    let color: Color
    let percentage: Double
}

enum AnalyticsPeriod: String, CaseIterable, Identifiable {
    case week = "Неделя"
    case month = "Месяц"
    case quarter = "Квартал"
    
    var id: String { rawValue }
    
    var dayCount: Int {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        }
    }
}

struct DailyData: Identifiable {
    let id = UUID()
    let date: Date
    let income: Double
    let expenses: Double
    let balance: Double
    let transactionCount: Int
}

struct LegendDot: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.caption2)
        }
    }
}

#Preview {
    AnalyticsView()
}
