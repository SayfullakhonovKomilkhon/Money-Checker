//
//  HomeView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI
import Charts

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @StateObject private var supabaseManager = SupabaseManager.shared
    
    @State private var activeSheet: SheetType?
    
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
        NavigationView {
            Group {
                if !viewModel.isAuthenticated {
                    // Состояние для неавторизованного пользователя
                    VStack(spacing: 24) {
                        Spacer()
                        
                        Image(systemName: "person.circle")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        VStack(spacing: 12) {
                            Text("Добро пожаловать в MoneyGramm!")
                                .font(.title2)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)
                            
                            Text("Войдите в аккаунт, чтобы начать отслеживать свои финансы")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Button(action: {
                            // Переход к настройкам для входа
                            // Здесь можно добавить навигацию к настройкам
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
                        
                        Text("Загрузка данных...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Приветствие и баланс
                            balanceSection
                            
                            // Круговая диаграмма
                            chartSection
                            
                            // Последние транзакции
                            recentTransactionsSection
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    }
                    .refreshable {
                        await viewModel.refreshData()
                    }
                }
            }
            .navigationTitle("Главная")
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(item: $activeSheet) { sheetType in
            switch sheetType {
            case .updateBalance(let currentBalance):
                UpdateBalanceView(currentBalance: currentBalance)
                    .onDisappear {
                        Task {
                            await viewModel.refreshData()
                        }
                    }
            case .transactionDetail(let transaction):
                TransactionDetailView(transaction: transaction)
            }
        }
        .task {
            await viewModel.loadDataIfNeeded()
        }
    }
    
    private var balanceSection: some View {
        VStack(spacing: 16) {
            // Приветствие
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Привет, \(supabaseManager.currentUser?.fullName ?? "Пользователь")!")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Вот ваш финансовый обзор")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Аватар пользователя
                AsyncImage(url: URL(string: supabaseManager.currentUser?.avatarUrl ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .foregroundColor(.gray)
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            }
            
            // Карточка баланса
            Button {
                if let balance = viewModel.userBalance {
                    activeSheet = .updateBalance(balance.balance)
                }
            } label: {
                VStack(spacing: 8) {
                    Text("Текущий баланс")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(viewModel.userBalance?.formattedAmount ?? "0 ₽")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                )
            }
        }
    }
    
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Обзор финансов")
                .font(.headline)
                .fontWeight(.semibold)
            
            if viewModel.chartData.isEmpty || viewModel.chartData.allSatisfy({ $0.amount == 0 }) {
                // Показываем заглушку когда данных нет
                VStack(spacing: 12) {
                    Image(systemName: "chart.pie")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("Пока нет данных для диаграммы")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Добавьте транзакции для просмотра статистики")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(height: 200)
                .frame(maxWidth: .infinity)
            } else {
                // Круговая диаграмма
                Chart(viewModel.chartData, id: \.category) { item in
                    SectorMark(
                        angle: .value("Amount", item.amount),
                        innerRadius: .ratio(0.4),
                        outerRadius: .ratio(0.8)
                    )
                    .foregroundStyle(item.color)
                    .opacity(0.8)
                }
                .frame(height: 200)
            }
            
            // Легенда
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 10) {
                ForEach(viewModel.chartData, id: \.category) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(item.color)
                            .frame(width: 12, height: 12)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.category)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(formatAmount(item.amount))
                                .font(.caption2)
                                .fontWeight(.semibold)
                        }
                        
                        Spacer()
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
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Последние транзакции")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("Все")
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .onTapGesture {
                        // Навигация к HistoryView будет осуществляться через SwipeNavigationView
                    }
            }
            
            if viewModel.recentTransactions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    
                    Text("Пока нет транзакций")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Добавьте первую транзакцию")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.recentTransactions.prefix(4)) { transaction in
                        TransactionRowView(transaction: transaction)
                            .onTapGesture {
                                activeSheet = .transactionDetail(transaction)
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
    
    private func formatAmount(_ amount: Double) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .currency
        numberFormatter.currencyCode = "RUB"
        numberFormatter.maximumFractionDigits = 0
        return numberFormatter.string(from: NSNumber(value: amount)) ?? "0 ₽"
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
        HStack(spacing: 12) {
            // Иконка категории
            Image(systemName: transaction.category.icon)
                .font(.title2)
                .foregroundColor(Color(hex: transaction.category.color))
                .frame(width: 40, height: 40)
                .background(Color(hex: transaction.category.color).opacity(0.1))
                .clipShape(Circle())
            
            // Информация о транзакции
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                HStack {
                    Text(transaction.category.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(transaction.shortDate)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Сумма транзакции
            Text(transaction.formattedAmount)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(transaction.transactionType == .income ? .green : .red)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    HomeView()
} 