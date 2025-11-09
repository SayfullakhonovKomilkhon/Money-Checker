//
//  HistoryView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @State private var selectedTransaction: TransactionWithCategory?
    
    var body: some View {
        NavigationView {
            Group {
                if !viewModel.isAuthenticated {
                    // Состояние для неавторизованного пользователя
                    VStack(spacing: 24) {
                        Spacer()
                        
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        VStack(spacing: 12) {
                            Text("История транзакций")
                                .font(.title2)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)
                            
                            Text("Войдите в аккаунт, чтобы просмотреть историю ваших транзакций")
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
                        
                        Text("Загрузка истории...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack(spacing: 0) {
                        // Поиск и фильтры
                        VStack(spacing: 12) {
                            // Поисковая строка
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondary)
                                
                                TextField("Поиск транзакций...", text: $viewModel.searchText)
                                    .textFieldStyle(PlainTextFieldStyle())
                                    .onChange(of: viewModel.searchText) { _ in
                                        viewModel.applyFilters()
                                    }
                                
                                if !viewModel.searchText.isEmpty {
                                    Button("Очистить") {
                                        viewModel.searchText = ""
                                    }
                                    .font(.caption)
                                    .foregroundColor(.blue)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                            
                            // Фильтр по типу
                            Picker("Фильтр", selection: $viewModel.selectedFilter) {
                                ForEach(HistoryViewModel.TransactionFilter.allCases, id: \.self) { filter in
                                    Text(filter.rawValue).tag(filter)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .onChange(of: viewModel.selectedFilter) { _ in
                                viewModel.applyFilters()
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        // Список транзакций
                        if viewModel.filteredTransactions.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "tray")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray)
                                
                                Text("Нет транзакций")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                
                                Text("Добавьте первую транзакцию")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 16) {
                                    ForEach(viewModel.groupedTransactions, id: \.0) { dateString, transactions in
                                        VStack(alignment: .leading, spacing: 12) {
                                            // Заголовок даты
                                            HStack {
                                                Text(dateString)
                                                    .font(.headline)
                                                    .fontWeight(.semibold)
                                                
                                                Spacer()
                                                
                                                Text("Всего: \(transactions.count)")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            .padding(.horizontal)
                                            
                                            // Транзакции за день
                                            ForEach(transactions) { transaction in
                                                TransactionRowView(transaction: transaction)
                                                    .onTapGesture {
                                                        selectedTransaction = transaction
                                                    }
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.top, 16)
                                .padding(.bottom, 20)
                            }
                        }
                    }
                    .refreshable {
                        await viewModel.refreshData()
                    }
                }
            }
            .navigationTitle("История")
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailView(transaction: transaction)
        }
        .task {
            await viewModel.loadDataIfNeeded()
        }
    }
} 