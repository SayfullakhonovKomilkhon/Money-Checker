//
//  UpdateBalanceView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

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
                    TextField("Введите новый баланс", text: $newBalance)
                        .keyboardType(.decimalPad)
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
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        saveBalance()
                    }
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
                    ProgressView()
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