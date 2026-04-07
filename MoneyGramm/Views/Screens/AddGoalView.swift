import SwiftUI

struct AddGoalView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    let onGoalCreated: (Goal) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var targetAmountText = ""
    @State private var currentAmountText = ""
    @State private var dueDate = Date().addingTimeInterval(86400 * 90)
    @State private var selectedCurrency: AppCurrency?
    @State private var showCurrencyPicker = false
    @State private var isSubmitting = false
    @FocusState private var focusedField: FormField?
    
    private enum FormField: Hashable {
        case title, target, current
    }
    
    private var inputCurrency: AppCurrency {
        selectedCurrency ?? currencyManager.primaryCurrency
    }
    
    private var parsedTarget: Double? {
        Double(targetAmountText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: "."))
    }
    
    private var parsedCurrent: Double? {
        let cleaned = currentAmountText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: ".")
        return cleaned.isEmpty ? 0 : Double(cleaned)
    }
    
    private var canSave: Bool {
        !title.isEmpty && (parsedTarget ?? 0) > 0
    }
    
    var body: some View {
        NavigationView {
            Form {
                amountSection
                infoSection
                dateSection
                submitSection
            }
            .navigationTitle("Новая цель")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Отмена") { dismiss() }
                }
            }
            .sheet(isPresented: $showCurrencyPicker) {
                TransactionCurrencyPicker(selected: $selectedCurrency)
            }
        }
    }
    
    private var amountSection: some View {
        Section(header: Text("Целевая сумма")) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(inputCurrency.symbol)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                    TextField("0", text: $targetAmountText)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .keyboardType(.decimalPad)
                        .focused($focusedField, equals: .target)
                }
                
                if let target = parsedTarget, target > 0 {
                    Text(currencyManager.format(target, currencyCode: inputCurrency.code))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                }
            }
            
            HStack(spacing: 8) {
                Button { showCurrencyPicker = true } label: {
                    HStack(spacing: 6) {
                        Text(inputCurrency.flag)
                        Text(inputCurrency.code).font(.subheadline.weight(.medium))
                        Image(systemName: "chevron.down").font(.caption2)
                    }
                    .foregroundColor(.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color(.systemGray6)))
                }
                .buttonStyle(.borderless)
                
                if selectedCurrency != nil && selectedCurrency?.code != currencyManager.primaryCurrency.code {
                    Button {
                        selectedCurrency = nil
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark.circle.fill").font(.caption)
                            Text("Сброс").font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Уже накоплено (необязательно)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(inputCurrency.symbol)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                    TextField("0", text: $currentAmountText)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .keyboardType(.decimalPad)
                        .focused($focusedField, equals: .current)
                }
            }
        }
    }
    
    private var infoSection: some View {
        Section(header: Text("Название цели")) {
            TextField("Например: Отпуск на море", text: $title)
                .focused($focusedField, equals: .title)
        }
    }
    
    private var dateSection: some View {
        Section(header: Text("Срок достижения")) {
            DatePicker("Дата", selection: $dueDate, in: Date()..., displayedComponents: .date)
            
            if let target = parsedTarget, target > 0 {
                let current = parsedCurrent ?? 0
                let remaining = max(target - current, 0)
                let days = max(Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 1, 1)
                let perDay = remaining / Double(days)
                let perMonth = remaining / max(Double(days) / 30.0, 1)
                
                VStack(spacing: 8) {
                    HStack {
                        Label("В день", systemImage: "calendar")
                            .font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Text(MoneyFormatter.shared.format(perDay))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.teal)
                    }
                    HStack {
                        Label("В месяц", systemImage: "calendar.badge.clock")
                            .font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Text(MoneyFormatter.shared.format(perMonth))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.accent)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
    
    private var submitSection: some View {
        Section {
            Button(action: saveGoal) {
                HStack {
                    Spacer()
                    if isSubmitting {
                        ProgressView().tint(.white)
                    } else {
                        Text("Создать цель")
                            .fontWeight(.bold)
                    }
                    Spacer()
                }
            }
            .disabled(!canSave || isSubmitting)
            .foregroundColor(.white)
            .listRowBackground(
                canSave
                    ? AnyView(AppTheme.primaryGradient)
                    : AnyView(Color(.systemGray4))
            )
        }
    }
    
    private func saveGoal() {
        guard let target = parsedTarget, target > 0 else { return }
        let current = parsedCurrent ?? 0
        
        isSubmitting = true
        focusedField = nil
        
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        
        Task {
            do {
                guard let userId = supabaseManager.currentUser?.id else { return }
                let newGoal = Goal(
                    id: UUID(),
                    userId: userId,
                    title: title,
                    targetAmount: target,
                    currentAmount: current,
                    dueDate: df.string(from: dueDate)
                )
                try await supabaseManager.addGoal(newGoal)
                await MainActor.run {
                    isSubmitting = false
                    onGoalCreated(newGoal)
                    dismiss()
                }
            } catch {
                await MainActor.run { isSubmitting = false }
            }
        }
    }
}

#Preview {
    AddGoalView { _ in }
}
