//
//  AnalyticsView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var userBalance: UserBalance?
    @State private var chartData: [DailyData] = []
    @State private var selectedPeriod: AnalyticsPeriod = .week
    @State private var isLoading = true
    @State private var isAuthenticated = false
    
    var body: some View {
        NavigationView {
            Group {
                if !isAuthenticated {
                    // Состояние для неавторизованного пользователя
                    VStack(spacing: 24) {
                        Spacer()
                        
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        VStack(spacing: 12) {
                            Text("Аналитика")
                                .font(.title2)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)
                            
                            Text("Войдите в аккаунт, чтобы просмотреть аналитику ваших финансов")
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
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Баланс
                            balanceCard
                            
                            // Период выбора
                            periodSelector
                            
                            // Основная диаграмма
                            mainChart
                            
                            // Статистика
                            statisticsSection
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    }
                    .refreshable {
                        await loadAnalyticsData()
                    }
                }
            }
            .navigationTitle("Аналитика")
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .task {
            checkAuthStatus()
            if isAuthenticated {
                await loadAnalyticsData()
            }
        }
    }
    
    private func checkAuthStatus() {
        isAuthenticated = supabaseManager.isAuthenticated
    }
    
    private var balanceCard: some View {
        VStack(spacing: 12) {
            Text("Текущий баланс")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(userBalance?.formattedAmount ?? "0 ₽")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            HStack(spacing: 24) {
                StatBox(
                    title: "Доходы",
                    value: totalIncome,
                    color: .green,
                    icon: "arrow.up.circle.fill"
                )
                
                StatBox(
                    title: "Расходы",
                    value: totalExpenses,
                    color: .red,
                    icon: "arrow.down.circle.fill"
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var periodSelector: some View {
        HStack {
            Text("Период:")
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
            
            Picker("Период", selection: $selectedPeriod) {
                ForEach(AnalyticsPeriod.allCases) { period in
                    Text(period.rawValue).tag(period)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .frame(maxWidth: 200)
        }
    }
    
    private var mainChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Баланс, доходы и расходы")
                .font(.headline)
                .fontWeight(.semibold)
            
            if chartData.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    
                    Text("Нет данных для отображения")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(height: 200)
                .frame(maxWidth: .infinity)
            } else {
                Chart {
                    ForEach(chartData) { data in
                        // Баланс - синий
                        BarMark(
                            x: .value("Date", data.date, unit: .day),
                            y: .value("Balance", data.balance)
                        )
                        .foregroundStyle(.blue)
                        .opacity(0.8)
                        
                        // Доходы - зеленый
                        BarMark(
                            x: .value("Date", data.date, unit: .day),
                            y: .value("Income", data.income)
                        )
                        .foregroundStyle(.green)
                        .opacity(0.8)
                        
                        // Расходы - красный (отрицательные значения)
                        BarMark(
                            x: .value("Date", data.date, unit: .day),
                            y: .value("Expenses", -data.expenses)
                        )
                        .foregroundStyle(.red)
                        .opacity(0.8)
                    }
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let intValue = value.as(Double.self) {
                                Text(formatCurrency(abs(intValue)))
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    }
                }
                .chartLegend(position: .bottom, alignment: .center) {
                    HStack(spacing: 20) {
                        HStack(spacing: 4) {
                            Rectangle()
                                .fill(.blue)
                                .frame(width: 12, height: 12)
                            Text("Баланс")
                                .font(.caption)
                        }
                        HStack(spacing: 4) {
                            Rectangle()
                                .fill(.green)
                                .frame(width: 12, height: 12)
                            Text("Доходы")
                                .font(.caption)
                        }
                        HStack(spacing: 4) {
                            Rectangle()
                                .fill(.red)
                                .frame(width: 12, height: 12)
                            Text("Расходы")
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Статистика за период")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                StatisticRow(
                    title: "Средний расход в день",
                    value: formatCurrency(averageDailyExpenses),
                    icon: "calendar",
                    color: .blue
                )
                
                Divider()
                
                StatisticRow(
                    title: "Самый большой расход",
                    value: formatCurrency(maxExpense),
                    icon: "arrow.up.circle",
                    color: .red
                )
                
                Divider()
                
                StatisticRow(
                    title: "Количество транзакций",
                    value: "\(totalTransactions)",
                    icon: "number.circle",
                    color: .purple
                )
                
                Divider()
                
                StatisticRow(
                    title: "Экономия/Трата",
                    value: formatCurrency(savingsOrLoss),
                    icon: savingsOrLoss >= 0 ? "plus.circle" : "minus.circle",
                    color: savingsOrLoss >= 0 ? .green : .red
                )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
    }
    
    // MARK: - Computed Properties
    private var totalIncome: String {
        let total = chartData.reduce(0) { $0 + $1.income }
        return formatCurrency(total)
    }
    
    private var totalExpenses: String {
        let total = chartData.reduce(0) { $0 + $1.expenses }
        return formatCurrency(total)
    }
    
    private var averageDailyExpenses: Double {
        guard !chartData.isEmpty else { return 0 }
        let total = chartData.reduce(0) { $0 + $1.expenses }
        return total / Double(chartData.count)
    }
    
    private var maxExpense: Double {
        chartData.map(\.expenses).max() ?? 0
    }
    
    private var totalTransactions: Int {
        chartData.reduce(0) { $0 + $1.transactionCount }
    }
    
    private var savingsOrLoss: Double {
        let income = chartData.reduce(0) { $0 + $1.income }
        let expenses = chartData.reduce(0) { $0 + $1.expenses }
        return income - expenses
    }
    
    // MARK: - Methods
    private func loadAnalyticsData() async {
        do {
            userBalance = try await supabaseManager.fetchUserBalance()
            await loadChartData()
        } catch {
            print("Error loading analytics data: \(error)")
        }
    }
    
    private func loadChartData() async {
        do {
            // Получаем все транзакции для выбранного периода
            let allTransactions = await supabaseManager.fetchTransactions()
            
            // Вычисляем баланс из доходов и расходов
            let totalIncome = allTransactions.filter { $0.transactionType == .income }.reduce(0) { $0 + $1.amount }
            let totalExpenses = allTransactions.filter { $0.transactionType == .expense }.reduce(0) { $0 + $1.amount }
            let balanceAmount = totalIncome - totalExpenses
            
            // Определяем период
            let calendar = Calendar.current
            let endDate = Date()
            let startDate = calendar.date(byAdding: .day, value: -selectedPeriod.dayCount, to: endDate) ?? endDate
            
            // Группируем транзакции по дням
            var dailyData: [Date: (income: Double, expenses: Double, count: Int)] = [:]
            
            // Инициализируем все дни в периоде
            var currentDate = startDate
            while currentDate <= endDate {
                let dayStart = calendar.startOfDay(for: currentDate)
                dailyData[dayStart] = (income: 0, expenses: 0, count: 0)
                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            }
            
            // Обрабатываем транзакции
            for transaction in allTransactions {
                let transactionDate = calendar.startOfDay(for: transaction.transactionDate)
                
                // Проверяем, что транзакция в выбранном периоде
                if transactionDate >= startDate && transactionDate <= endDate {
                    let amount = transaction.amount
                    
                    if dailyData[transactionDate] != nil {
                        if transaction.transactionType == .income {
                            dailyData[transactionDate]?.income += amount
                        } else {
                            dailyData[transactionDate]?.expenses += amount
                        }
                        dailyData[transactionDate]?.count += 1
                    }
                }
            }
            
            // Создаем данные для диаграммы
            var chartDataArray: [DailyData] = []
            currentDate = startDate
            
            while currentDate <= endDate {
                let dayStart = calendar.startOfDay(for: currentDate)
                let dayData = dailyData[dayStart] ?? (income: 0, expenses: 0, count: 0)
                
                chartDataArray.append(DailyData(
                    date: currentDate,
                    income: dayData.income,
                    expenses: dayData.expenses,
                    balance: balanceAmount, // Показываем общий баланс для всех дней
                    transactionCount: dayData.count
                ))
                
                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            }
            
            chartData = chartDataArray
            
        } catch {
            print("Error loading chart data: \(error)")
            // В случае ошибки показываем пустые данные
            chartData = []
        }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "RUB"
        return formatter.string(from: NSNumber(value: amount)) ?? "0 ₽"
    }
}

// MARK: - Supporting Types and Views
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
    let balance: Double // Добавлено поле для баланса
    let transactionCount: Int
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct StatisticRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
}

#Preview {
    AnalyticsView()
} 