import SwiftUI
import Charts

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @StateObject private var supabaseManager = SupabaseManager.shared
    
    @State private var activeSheet: SheetType?
    @State private var balanceAppeared = false
    
    enum SheetType: Identifiable {
        case updateBalance(Double)
        case transactionDetail(TransactionWithCategory)
        
        var id: String {
            switch self {
            case .updateBalance: return "updateBalance"
            case .transactionDetail: return "transactionDetail"
            }
        }
    }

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
        .sheet(item: $activeSheet) { sheetType in
            switch sheetType {
            case .updateBalance(let currentBalance):
                UpdateBalanceView(currentBalance: currentBalance)
                    .onDisappear { Task { await viewModel.refreshData() } }
            case .transactionDetail(let transaction):
                TransactionDetailView(transaction: transaction)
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
                greetingRow
                balanceHeroCard
                quickStatsRow
                chartSection
                recentTransactionsSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .refreshable { await viewModel.refreshData() }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.15)) {
                balanceAppeared = true
            }
        }
    }
    
    // MARK: - Greeting
    
    private var greetingRow: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text(greetingText)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(1)
                
                Text(supabaseManager.currentUser?.fullName ?? "Пользователь")
                    .font(.title2.weight(.bold))
            }
            
            Spacer()
            
            AsyncImage(url: URL(string: supabaseManager.currentUser?.avatarUrl ?? "")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent, AppTheme.teal],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text(String((supabaseManager.currentUser?.fullName ?? "U").prefix(1)).uppercased())
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                }
            }
            .frame(width: 50, height: 50)
            .clipShape(Circle())
            .overlay(
                Circle().stroke(AppTheme.teal.opacity(0.4), lineWidth: 2)
            )
        }
    }
    
    // MARK: - Balance Hero Card
    
    private var balanceHeroCard: some View {
        Button {
            if let balance = viewModel.userBalance {
                activeSheet = .updateBalance(balance.balance)
            }
        } label: {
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
                    .fill(AppTheme.teal.opacity(0.06))
                    .frame(width: 200, height: 200)
                    .offset(x: 100, y: -60)
                
                Circle()
                    .fill(AppTheme.accent.opacity(0.05))
                    .frame(width: 160, height: 160)
                    .offset(x: -110, y: 70)
                
                VStack(spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ОБЩИЙ БАЛАНС")
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(.white.opacity(0.5))
                                .tracking(1.5)
                            
                            Text(viewModel.userBalance?.formattedAmount ?? "$0.00")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .scaleEffect(balanceAppeared ? 1 : 0.8)
                                .opacity(balanceAppeared ? 1 : 0)
                        }
                        
                        Spacer()
                        
                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.08))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: "pencil.line")
                                .font(.body.weight(.medium))
                                .foregroundColor(AppTheme.teal)
                        }
                    }
                    
                    Divider().background(.white.opacity(0.1))
                    
                    HStack(spacing: 0) {
                        miniStatItem(
                            icon: "arrow.up.right",
                            label: "Доходы",
                            value: incomeValue,
                            color: AppTheme.income
                        )
                        
                        Rectangle()
                            .fill(.white.opacity(0.08))
                            .frame(width: 1, height: 36)
                        
                        miniStatItem(
                            icon: "arrow.down.right",
                            label: "Расходы",
                            value: expenseValue,
                            color: AppTheme.expense
                        )
                    }
                }
                .padding(22)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: Color(hex: "2C5364").opacity(0.4), radius: 20, x: 0, y: 10)
        }
    }
    
    private func miniStatItem(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 30, height: 30)
                Image(systemName: icon)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.45))
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Quick Stats
    
    private var quickStatsRow: some View {
        HStack(spacing: 12) {
            quickStatCard(
                title: "Транзакции",
                value: "\(viewModel.recentTransactions.count)",
                icon: "arrow.left.arrow.right",
                gradient: LinearGradient(colors: [AppTheme.accent.opacity(0.8), AppTheme.accent], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            
            quickStatCard(
                title: "Баланс",
                value: balanceChange >= 0 ? "+\(formatShort(balanceChange))" : formatShort(balanceChange),
                icon: balanceChange >= 0 ? "chart.line.uptrend.xyaxis" : "chart.line.downtrend.xyaxis",
                gradient: balanceChange >= 0
                    ? LinearGradient(colors: [AppTheme.income.opacity(0.8), AppTheme.income], startPoint: .topLeading, endPoint: .bottomTrailing)
                    : LinearGradient(colors: [AppTheme.expense.opacity(0.8), AppTheme.expense], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
        }
    }
    
    private func quickStatCard(title: String, value: String, icon: String, gradient: LinearGradient) -> some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.white.opacity(0.2))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.75))
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(gradient)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Chart Section
    
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Обзор финансов")
            
            if viewModel.chartData.isEmpty || viewModel.chartData.allSatisfy({ $0.amount == 0 }) {
                emptyChartPlaceholder
            } else {
                ZStack {
                    Chart(viewModel.chartData, id: \.category) { item in
                        SectorMark(
                            angle: .value("Amount", item.amount),
                            innerRadius: .ratio(0.6),
                            outerRadius: .ratio(0.9),
                            angularInset: 2
                        )
                        .foregroundStyle(item.color.gradient)
                        .cornerRadius(6)
                    }
                    .frame(height: 190)
                    
                    VStack(spacing: 2) {
                        Text("Всего")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(formatAmount(viewModel.chartData.reduce(0) { $0 + $1.amount }))
                            .font(.headline.weight(.bold))
                    }
                }
                
                HStack(spacing: 0) {
                    ForEach(viewModel.chartData, id: \.category) { item in
                        if item.amount > 0 {
                            VStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(item.color.gradient)
                                    .frame(width: 24, height: 4)
                                Text(item.category)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text(formatAmount(item.amount))
                                    .font(.caption.weight(.bold))
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    private var emptyChartPlaceholder: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), style: StrokeStyle(lineWidth: 8, dash: [8, 6]))
                    .frame(width: 100, height: 100)
                Image(systemName: "chart.pie")
                    .font(.system(size: 36))
                    .foregroundStyle(AppTheme.primaryGradient)
            }
            Text("Нет данных")
                .font(.subheadline.weight(.medium))
            Text("Добавьте транзакции для просмотра статистики")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 190)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Recent Transactions
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Последние транзакции", trailing: "Все")
            
            if viewModel.recentTransactions.isEmpty {
                VStack(spacing: 14) {
                    Image(systemName: "tray")
                        .font(.system(size: 32))
                        .foregroundStyle(AppTheme.primaryGradient)
                    Text("Пока нет транзакций")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.recentTransactions.prefix(5).enumerated()), id: \.element.id) { index, transaction in
                        TransactionRowView(transaction: transaction)
                            .onTapGesture {
                                activeSheet = .transactionDetail(transaction)
                            }
                        
                        if index < min(viewModel.recentTransactions.count, 5) - 1 {
                            Divider().padding(.leading, 60)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
        )
    }
    
    // MARK: - Unauthenticated
    
    private var unauthenticatedView: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 110, height: 110)
                    .shadow(color: AppTheme.income.opacity(0.3), radius: 24)
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 54))
                    .foregroundColor(.white)
            }
            VStack(spacing: 10) {
                Text("Добро пожаловать!")
                    .font(.title.weight(.bold))
                Text("Войдите, чтобы начать отслеживать свои финансы")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            AccentButton("Войти в аккаунт", icon: "arrow.right.circle.fill") { }
                .padding(.horizontal, 40)
            Spacer()
        }
        .padding()
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5).tint(AppTheme.income)
            Text("Загрузка данных...")
                .font(.subheadline).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helpers
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Доброе утро"
        case 12..<17: return "Добрый день"
        case 17..<22: return "Добрый вечер"
        default: return "Доброй ночи"
        }
    }
    
    private var incomeValue: String {
        formatAmount(viewModel.chartData.first(where: { $0.category == "Income" })?.amount ?? 0)
    }
    
    private var expenseValue: String {
        formatAmount(viewModel.chartData.first(where: { $0.category == "Expenses" })?.amount ?? 0)
    }
    
    private var balanceChange: Double {
        let inc = viewModel.chartData.first(where: { $0.category == "Income" })?.amount ?? 0
        let exp = viewModel.chartData.first(where: { $0.category == "Expenses" })?.amount ?? 0
        return inc - exp
    }
    
    private func formatAmount(_ amount: Double) -> String {
        MoneyFormatter.shared.format(amount)
    }
    
    private func formatShort(_ amount: Double) -> String {
        let symbol = CurrencyManager.shared.primaryCurrency.symbol
        let a = abs(amount)
        if a >= 1_000_000 { return String(format: "\(symbol)%.1fM", amount / 1_000_000) }
        if a >= 1_000 { return String(format: "\(symbol)%.1fK", amount / 1_000) }
        return formatAmount(amount)
    }
}

// MARK: - Supporting Views

struct ChartData {
    let category: String
    let amount: Double
    let color: Color
}

struct TransactionRowView: View {
    let transaction: TransactionWithCategory
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: transaction.category.color).opacity(0.1))
                    .frame(width: 46, height: 46)
                Image(systemName: transaction.category.icon)
                    .font(.body.weight(.semibold))
                    .foregroundColor(Color(hex: transaction.category.color))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Text(transaction.category.name)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(transaction.transactionType == .income ? "+" : "-")\(transaction.formattedAmount)")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(transaction.transactionType == .income ? AppTheme.income : AppTheme.expense)
                Text(transaction.shortDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 10)
    }
}

#Preview {
    HomeView()
}
