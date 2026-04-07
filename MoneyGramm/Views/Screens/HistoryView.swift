import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @State private var selectedTransaction: TransactionWithCategory?
    @State private var summaryAppeared = false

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
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailView(transaction: transaction)
        }
        .task {
            await viewModel.loadDataIfNeeded()
        }
    }

    // MARK: - Main Content

    private var mainContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                headerRow
                summaryCard
                searchBar
                filterSegment
                transactionsContent
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .refreshable { await viewModel.refreshData() }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.15)) {
                summaryAppeared = true
            }
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("ИСТОРИЯ")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)
                    .tracking(1.5)

                Text("Транзакции")
                    .font(.title.weight(.bold))
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(AppTheme.accentGradient)
                    .frame(width: 44, height: 44)
                    .shadow(color: AppTheme.accent.opacity(0.3), radius: 8, x: 0, y: 4)

                Image(systemName: "clock.arrow.circlepath")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.white)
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
                .frame(width: 180, height: 180)
                .offset(x: 110, y: -50)

            Circle()
                .fill(AppTheme.expense.opacity(0.05))
                .frame(width: 140, height: 140)
                .offset(x: -120, y: 60)

            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ИТОГО ЗА ПЕРИОД")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.white.opacity(0.5))
                            .tracking(1.5)

                        Text(formatAmount(totalNet))
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(totalNet >= 0 ? AppTheme.income : AppTheme.expense)
                            .scaleEffect(summaryAppeared ? 1 : 0.8)
                            .opacity(summaryAppeared ? 1 : 0)
                    }

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.08))
                            .frame(width: 44, height: 44)

                        Image(systemName: totalNet >= 0 ? "chart.line.uptrend.xyaxis" : "chart.line.downtrend.xyaxis")
                            .font(.body.weight(.medium))
                            .foregroundColor(totalNet >= 0 ? AppTheme.income : AppTheme.expense)
                    }
                }

                Divider().background(.white.opacity(0.1))

                HStack(spacing: 0) {
                    summaryStatItem(
                        icon: "arrow.up.right",
                        label: "Доходы",
                        value: formatAmount(totalIncome),
                        color: AppTheme.income
                    )

                    Rectangle()
                        .fill(.white.opacity(0.08))
                        .frame(width: 1, height: 36)

                    summaryStatItem(
                        icon: "arrow.down.right",
                        label: "Расходы",
                        value: formatAmount(totalExpenses),
                        color: AppTheme.expense
                    )

                    Rectangle()
                        .fill(.white.opacity(0.08))
                        .frame(width: 1, height: 36)

                    summaryStatItem(
                        icon: "number",
                        label: "Записей",
                        value: "\(viewModel.filteredTransactions.count)",
                        color: AppTheme.warm
                    )
                }
            }
            .padding(22)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(hex: "2C5364").opacity(0.4), radius: 20, x: 0, y: 10)
    }

    private func summaryStatItem(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 28, height: 28)
                Image(systemName: icon)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.45))
                Text(value)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.body.weight(.medium))
                .foregroundColor(AppTheme.accent.opacity(0.7))

            TextField("Поиск по транзакциям...", text: $viewModel.searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .font(.subheadline)
                .onChange(of: viewModel.searchText) { _ in
                    viewModel.applyFilters()
                }

            if !viewModel.searchText.isEmpty {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.searchText = ""
                        viewModel.applyFilters()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(.systemGray5))
                            .frame(width: 24, height: 24)
                        Image(systemName: "xmark")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.25), .white.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
        )
    }

    // MARK: - Custom Segmented Control

    private var filterSegment: some View {
        HStack(spacing: 6) {
            ForEach(HistoryViewModel.TransactionFilter.allCases, id: \.self) { filter in
                filterButton(for: filter)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }

    private func filterButton(for filter: HistoryViewModel.TransactionFilter) -> some View {
        let isSelected = viewModel.selectedFilter == filter

        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                viewModel.selectedFilter = filter
                viewModel.applyFilters()
            }
        } label: {
            HStack(spacing: 6) {
                if isSelected {
                    Circle()
                        .fill(filterColor(for: filter))
                        .frame(width: 6, height: 6)
                        .transition(.scale.combined(with: .opacity))
                }

                Text(filterLabel(for: filter))
                    .font(.subheadline.weight(isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? .white : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(filterGradient(for: filter))
                            .shadow(color: filterColor(for: filter).opacity(0.3), radius: 6, x: 0, y: 3)
                            .transition(.opacity)
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Transactions Content

    @ViewBuilder
    private var transactionsContent: some View {
        if viewModel.filteredTransactions.isEmpty {
            emptyStateView
        } else {
            LazyVStack(spacing: 20) {
                ForEach(viewModel.groupedTransactions, id: \.0) { dateString, transactions in
                    transactionGroup(dateString: dateString, transactions: transactions)
                }
            }
        }
    }

    private func transactionGroup(dateString: String, transactions: [TransactionWithCategory]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(AppTheme.primaryGradient)
                        .frame(width: 3, height: 16)

                    Text(dateString)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.primary)
                }

                Spacer()

                Text("\(transactions.count)")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(AppTheme.accentGradient)
                            .shadow(color: AppTheme.accent.opacity(0.2), radius: 4, x: 0, y: 2)
                    )

                let dayIncome = transactions.filter { $0.transactionType == .income }.reduce(0) { $0 + $1.amount }
                let dayExpense = transactions.filter { $0.transactionType == .expense }.reduce(0) { $0 + $1.amount }
                let dayNet = dayIncome - dayExpense

                Text(dayNet >= 0 ? "+\(formatShort(dayNet))" : formatShort(dayNet))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(dayNet >= 0 ? AppTheme.income : AppTheme.expense)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 12)

            VStack(spacing: 0) {
                ForEach(Array(transactions.enumerated()), id: \.element.id) { index, transaction in
                    TransactionRowView(transaction: transaction)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedTransaction = transaction
                        }

                    if index < transactions.count - 1 {
                        Divider()
                            .padding(.leading, 60)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
            )
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 40)

            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient.opacity(0.08))
                    .frame(width: 120, height: 120)

                Circle()
                    .fill(AppTheme.primaryGradient.opacity(0.12))
                    .frame(width: 80, height: 80)

                Image(systemName: viewModel.searchText.isEmpty ? "tray.fill" : "magnifyingglass")
                    .font(.system(size: 36))
                    .foregroundStyle(AppTheme.primaryGradient)
            }

            VStack(spacing: 10) {
                Text(viewModel.searchText.isEmpty ? "Нет транзакций" : "Ничего не найдено")
                    .font(.title3.weight(.bold))

                Text(viewModel.searchText.isEmpty
                     ? "Здесь появится история ваших\nфинансовых операций"
                     : "Попробуйте изменить поисковый\nзапрос или фильтр")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }

            if !viewModel.searchText.isEmpty {
                Button {
                    withAnimation {
                        viewModel.searchText = ""
                        viewModel.selectedFilter = .all
                        viewModel.applyFilters()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.caption.weight(.semibold))
                        Text("Сбросить фильтры")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(AppTheme.accent)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(AppTheme.accent.opacity(0.1))
                    )
                }
            }

            Spacer().frame(height: 40)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Unauthenticated

    private var unauthenticatedView: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppTheme.accentGradient.opacity(0.1))
                    .frame(width: 130, height: 130)

                Circle()
                    .fill(AppTheme.accentGradient.opacity(0.15))
                    .frame(width: 100, height: 100)

                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 44))
                    .foregroundStyle(AppTheme.accentGradient)
            }

            VStack(spacing: 12) {
                Text("История транзакций")
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)

                Text("Войдите в аккаунт, чтобы просмотреть\nисторию ваших транзакций")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }

            AccentButton("Войти в аккаунт", icon: "person.circle") { }
                .padding(.horizontal, 32)

            Spacer()
        }
        .padding()
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(AppTheme.income)
            Text("Загрузка истории...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helpers

    private var totalIncome: Double {
        viewModel.filteredTransactions
            .filter { $0.transactionType == .income }
            .reduce(0) { $0 + $1.amount }
    }

    private var totalExpenses: Double {
        viewModel.filteredTransactions
            .filter { $0.transactionType == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    private var totalNet: Double {
        totalIncome - totalExpenses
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

    private func filterLabel(for filter: HistoryViewModel.TransactionFilter) -> String {
        switch filter {
        case .all: return "Все"
        case .income: return "Доходы"
        case .expense: return "Расходы"
        }
    }

    private func filterColor(for filter: HistoryViewModel.TransactionFilter) -> Color {
        switch filter {
        case .all: return AppTheme.accent
        case .income: return AppTheme.income
        case .expense: return AppTheme.expense
        }
    }

    private func filterGradient(for filter: HistoryViewModel.TransactionFilter) -> LinearGradient {
        switch filter {
        case .all:
            return AppTheme.accentGradient
        case .income:
            return LinearGradient(
                colors: [AppTheme.income.opacity(0.9), AppTheme.income],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .expense:
            return LinearGradient(
                colors: [AppTheme.expense.opacity(0.9), AppTheme.expense],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

#Preview {
    HistoryView()
}
