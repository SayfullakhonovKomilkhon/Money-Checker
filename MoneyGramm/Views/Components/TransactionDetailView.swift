import SwiftUI

struct TransactionDetailView: View {
    let transaction: TransactionWithCategory
    @Environment(\.dismiss) private var dismiss
    @State private var showEditTransaction = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    mainInfoSection
                    detailsSection
                    actionsSection
                }
                .padding()
            }
            .navigationTitle("Детали транзакции")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                }
            }
            .sheet(isPresented: $showEditTransaction) {
                EditTransactionView(transaction: transaction)
            }
        }
    }
    
    private var mainInfoSection: some View {
        GradientCard(gradient: transaction.transactionType == .income
            ? LinearGradient(colors: [Color(hex: "0D2818"), Color(hex: "1A3A2A")], startPoint: .topLeading, endPoint: .bottomTrailing)
            : LinearGradient(colors: [Color(hex: "2A0D0D"), Color(hex: "3A1A1A")], startPoint: .topLeading, endPoint: .bottomTrailing)
        ) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color(hex: transaction.category.color).opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: transaction.category.icon)
                        .font(.system(size: 36))
                        .foregroundColor(Color(hex: transaction.category.color))
                }
                
                Text("\(transaction.transactionType == .income ? "+" : "-")\(transaction.formattedAmount)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(transaction.transactionType == .income ? AppTheme.income : AppTheme.expense)
                
                Text(transaction.description)
                    .font(.body.weight(.medium))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    private var detailsSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                Text("Информация")
                    .font(.headline.weight(.bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(spacing: 14) {
                    DetailRow(label: "Категория", value: transaction.category.name)
                    Divider()
                    DetailRow(label: "Тип", value: transaction.transactionType.displayName)
                    Divider()
                    DetailRow(label: "Дата", value: transaction.formattedDate)
                    Divider()
                    DetailRow(label: "Способ ввода", value: "Manual")
                }
            }
        }
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            AccentButton("Редактировать", icon: "pencil", gradient: AppTheme.accentGradient) {
                showEditTransaction = true
            }
            
            Button(action: deleteTransaction) {
                HStack(spacing: 8) {
                    Image(systemName: "trash")
                    Text("Удалить")
                        .fontWeight(.semibold)
                }
                .foregroundColor(AppTheme.expense)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                        .fill(AppTheme.expense.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                                .stroke(AppTheme.expense.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
    }
    
    private func deleteTransaction() {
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
                .font(.subheadline.weight(.medium))
        }
    }
}

struct EditTransactionView: View {
    let transaction: TransactionWithCategory
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 50))
                    .foregroundStyle(AppTheme.primaryGradient)
                
                Text("Редактирование транзакции")
                    .font(.title2.weight(.semibold))
                
                Text("Функция в разработке")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding(.top, 60)
            .navigationTitle("Редактировать")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") { dismiss() }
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
