//
//  AddGoalView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct AddGoalView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    let onGoalCreated: (Goal) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var targetAmount = ""
    @State private var currentAmount = ""
    @State private var dueDate = Date()
    @State private var isSubmitting = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Информация о цели") {
                    TextField("Название цели", text: $title)
                    
                    TextField("Целевая сумма", text: $targetAmount)
                        .keyboardType(.decimalPad)
                    
                    TextField("Текущая сумма (опционально)", text: $currentAmount)
                        .keyboardType(.decimalPad)
                }
                
                Section("Срок достижения") {
                    DatePicker("Дата", selection: $dueDate, in: Date()..., displayedComponents: .date)
                }
            }
            .navigationTitle("Новая цель")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { 
                        dismiss() 
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        Task {
                            await saveGoal()
                        }
                    }
                    .disabled(title.isEmpty || targetAmount.isEmpty || isSubmitting)
                }
            }
        }
        .formStyle(.grouped)
    }
    
    private func saveGoal() async {
        guard !title.isEmpty,
              let target = Double(targetAmount) else { return }
        
        isSubmitting = true
        defer { isSubmitting = false }
        
        let current = Double(currentAmount) ?? 0.0
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dueDateString = dateFormatter.string(from: dueDate)
        
        do {
            guard let userId = supabaseManager.currentUser?.id else { return }
            
            let newGoal = Goal(
                id: UUID(),
                userId: userId,
                title: title,
                targetAmount: target,
                currentAmount: current,
                dueDate: dueDateString
            )
            
            try await supabaseManager.addGoal(newGoal)
            onGoalCreated(newGoal)
            dismiss()
        } catch {
            print("Error saving goal: \(error)")
        }
    }
}

#Preview {
    AddGoalView { _ in }
} 