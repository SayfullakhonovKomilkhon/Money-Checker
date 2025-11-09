//
//  TransactionDetailView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct TransactionDetailView: View {
    let transaction: TransactionWithCategory
    @Environment(\.dismiss) private var dismiss
    @State private var showEditTransaction = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Основная информация
                    mainInfoSection
                    
                    // Детали транзакции
                    detailsSection
                    
                    // Кнопки действий
                    actionsSection
                }
                .padding()
            }
            .navigationTitle("Детали транзакции")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showEditTransaction) {
                EditTransactionView(transaction: transaction)
            }
        }
    }
    
    private var mainInfoSection: some View {
        VStack(spacing: 16) {
            // Иконка категории
            Image(systemName: transaction.category.icon)
                .font(.system(size: 60))
                .foregroundColor(Color(hex: transaction.category.color))
                .frame(width: 100, height: 100)
                .background(Color(hex: transaction.category.color).opacity(0.1))
                .clipShape(Circle())
            
            // Сумма
            Text(transaction.formattedAmount)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(transaction.transactionType == .income ? .green : .red)
            
            // Описание
            Text(transaction.description)
                .font(.title3)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var detailsSection: some View {
        VStack(spacing: 16) {
            Text("Информация о транзакции")
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                DetailRow(label: "Категория", value: transaction.category.name)
                Divider()
                DetailRow(label: "Тип", value: transaction.transactionType.displayName)
                Divider()
                DetailRow(label: "Дата", value: transaction.formattedDate)
                Divider()
                DetailRow(label: "Способ ввода", value: "Manual")
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: { showEditTransaction = true }) {
                Label("Редактировать", systemImage: "pencil")
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            Button(action: deleteTransaction) {
                Label("Удалить", systemImage: "trash")
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
    }
    
    private func deleteTransaction() {
        // TODO: Реализовать удаление транзакции
        dismiss()
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

struct EditTransactionView: View {
    let transaction: TransactionWithCategory
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Редактирование транзакции")
                    .font(.title2)
                    .padding()
                
                Text("Функция в разработке")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Редактировать")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        dismiss()
                    }
                    .disabled(true)
                }
            }
        }
    }
}

#Preview {
    TransactionDetailView(
        transaction: TransactionWithCategory(
            id: UUID(),
            userId: UUID(),
            amount: 1000.0,
            description: "Пример",
            transactionDate: Date(),
            transactionType: .expense,
            category: Category.defaultExpenseCategories[0]
        )
    )
} 