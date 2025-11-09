//
//  SavingsView.swift
//  MoneyGramm
//
//  Created by Mac on 09/07/25.
//

import SwiftUI

struct SavingsView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var savings: [Saving] = []
    @State private var savingsGoals: [SavingsGoal] = []
    @State private var isLoading = false
    @State private var showAddSaving = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if isLoading {
                        ProgressView("Загрузка...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        // Общая сумма накоплений
                        totalSavingsCard
                        
                        // Цели накоплений
                        savingsGoalsSection
                        
                        // Накопления
                        savingsSection
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .navigationTitle("Копилка")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddSaving = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSaving) {
                AddSavingView()
            }
            .onAppear {
                loadData()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var totalSavingsCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "banknote.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text("Общие накопления")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            HStack {
                Text("₽\(totalSavingsAmount, specifier: "%.2f")")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var savingsGoalsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Цели накоплений")
                    .font(.headline)
                
                Spacer()
            }
            
            if savingsGoals.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "target")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("Нет целей накоплений")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(savingsGoals) { goal in
                        SavingsGoalCard(goal: goal)
                    }
                }
            }
        }
    }
    
    private var savingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Накопления")
                    .font(.headline)
                
                Spacer()
            }
            
            if savings.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "banknote")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("Нет накоплений")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(savings) { saving in
                        SavingsCard(saving: saving)
                    }
                }
            }
        }
    }
    
    private var totalSavingsAmount: Double {
        savings.reduce(0) { $0 + $1.amount }
    }
    
    private func loadData() {
        isLoading = true
        
        Task {
            do {
                async let goalsData = supabaseManager.fetchSavings()
                
                let fetchedGoals = await goalsData
                
                await MainActor.run {
                    self.savings = []
                    self.savingsGoals = fetchedGoals
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
}

struct SavingsGoalCard: View {
    let goal: SavingsGoal
    
    private var progress: Double {
        goal.targetAmount > 0 ? min(goal.currentAmount / goal.targetAmount, 1.0) : 0
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(goal.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("₽\(goal.currentAmount, specifier: "%.2f") / ₽\(goal.targetAmount, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            
            HStack {
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                
                Spacer()
                
                Text("до \(goal.deadline)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct SavingsCard: View {
    let saving: Saving
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(saving.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(saving.savingTypeDisplayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(saving.createdAt)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("₽\(saving.amount, specifier: "%.2f")")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// Временная заглушка для AddSavingView
struct AddSavingView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Добавление накопления")
                    .font(.title2)
                
                Text("Эта функция будет реализована позже")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Новое накопление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SavingsView()
} 