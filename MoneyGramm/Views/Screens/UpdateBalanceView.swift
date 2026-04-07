import SwiftUI

struct UpdateBalanceView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var supabaseManager = SupabaseManager.shared
    
    let currentBalance: Double
    @State private var newBalance: String = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    HStack {
                        Text("$")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.income)
                        TextField("0.00", text: $newBalance)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .keyboardType(.decimalPad)
                    }
                } header: {
                    Text("Текущий баланс: \(currentBalance.formatted(.currency(code: "USD")))")
                } footer: {
                    Text("Введите новую сумму баланса")
                }
            }
            .navigationTitle("Изменить баланс")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") { saveBalance() }
                        .fontWeight(.semibold)
                        .foregroundColor(AppTheme.income)
                        .disabled(isLoading || newBalance.isEmpty)
                }
            }
            .alert("Ошибка", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
            .disabled(isLoading)
            .overlay {
                if isLoading {
                    ProgressView().tint(AppTheme.income)
                }
            }
        }
        .onAppear {
            newBalance = currentBalance.formatted(.number.grouping(.never))
        }
    }
    
    private func saveBalance() {
        guard let amount = Double(newBalance.replacingOccurrences(of: ",", with: ".")) else {
            errorMessage = "Неверный формат суммы"
            showError = true
            return
        }
        
        isLoading = true
        Task {
            do {
                try await supabaseManager.updateUserBalance(amount)
                await MainActor.run {
                    DataRefreshManager.shared.notifyBalanceUpdated()
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Не удалось обновить баланс: \(error.localizedDescription)"
                    showError = true
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    UpdateBalanceView(currentBalance: 1000.0)
}
