import SwiftUI

struct SavingsView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var savings: [Saving] = []
    @State private var savingsGoals: [SavingsGoal] = []
    @State private var isLoading = false
    @State private var showAddSaving = false
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    if isLoading {
                        VStack(spacing: 16) {
                            ProgressView().tint(AppTheme.income)
                            Text("Загрузка...").font(.subheadline).foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        totalSavingsCard
                        savingsGoalsSection
                        savingsSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .navigationTitle("Копилка")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddSaving = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(AppTheme.primaryGradient)
                    }
                }
            }
            .sheet(isPresented: $showAddSaving) {
                AddSavingView()
            }
            .onAppear { loadData() }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var totalSavingsCard: some View {
        GradientCard(gradient: LinearGradient(colors: [Color(hex: "0D2818"), Color(hex: "1A3A2A"), Color(hex: "0D3018")], startPoint: .topLeading, endPoint: .bottomTrailing)) {
            VStack(spacing: 10) {
                HStack {
                    Image(systemName: "leaf.fill")
                        .font(.title3)
                        .foregroundColor(AppTheme.income)
                    Text("Общие накопления")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                }
                
                HStack {
                    Text("$\(totalSavingsAmount, specifier: "%.2f")")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                }
            }
        }
    }
    
    private var savingsGoalsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Цели накоплений")
            
            if savingsGoals.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "target")
                        .font(.system(size: 36))
                        .foregroundStyle(AppTheme.primaryGradient)
                    Text("Нет целей накоплений")
                        .font(.subheadline).foregroundColor(.secondary)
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
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Накопления")
            
            if savings.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "banknote")
                        .font(.system(size: 36))
                        .foregroundStyle(AppTheme.primaryGradient)
                    Text("Нет накоплений")
                        .font(.subheadline).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(savings) { saving in
                        SavingsItemCard(saving: saving)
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
                await MainActor.run { self.isLoading = false }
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
        GlassCard(padding: 16) {
            VStack(spacing: 12) {
                HStack {
                    Text(goal.title).font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("$\(goal.currentAmount, specifier: "%.0f") / $\(goal.targetAmount, specifier: "%.0f")")
                        .font(.caption).foregroundColor(.secondary)
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5).fill(Color(.systemGray5)).frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.primaryGradient)
                            .frame(width: max(geo.size.width * progress, 0), height: 8)
                    }
                }
                .frame(height: 8)
                
                HStack {
                    Text("\(Int(progress * 100))%")
                        .font(.caption.weight(.bold)).foregroundColor(AppTheme.income)
                    Spacer()
                    Label("до \(goal.deadline)", systemImage: "calendar")
                        .font(.caption2).foregroundColor(.secondary)
                }
            }
        }
    }
}

struct SavingsItemCard: View {
    let saving: Saving
    
    var body: some View {
        GlassCard(padding: 16) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppTheme.income.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: "banknote.fill")
                        .font(.body).foregroundColor(AppTheme.income)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(saving.title).font(.subheadline.weight(.semibold))
                    Text(saving.savingTypeDisplayName).font(.caption).foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("$\(saving.amount, specifier: "%.2f")")
                    .font(.subheadline.weight(.bold)).foregroundColor(AppTheme.income)
            }
        }
    }
}

struct AddSavingView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Spacer()
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 50))
                    .foregroundStyle(AppTheme.primaryGradient)
                Text("Добавление накопления").font(.title2.weight(.semibold))
                Text("Эта функция будет реализована позже").foregroundColor(.secondary)
                Spacer()
            }
            .navigationTitle("Новое накопление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Отмена") { dismiss() } }
            }
        }
    }
}

#Preview {
    SavingsView()
}
