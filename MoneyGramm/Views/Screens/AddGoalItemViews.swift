import SwiftUI

// MARK: - Add Debt View

struct AddDebtView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    let onCreated: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amountText = ""
    @State private var dueDate = Date().addingTimeInterval(86400 * 30)
    @State private var status = "pending"
    @State private var selectedCurrency: AppCurrency?
    @State private var showCurrencyPicker = false
    @State private var isSubmitting = false
    @FocusState private var focusedField: DebtField?
    
    private enum DebtField: Hashable { case title, amount }
    
    private let statuses = [
        ("pending", "В ожидании", "clock", AppTheme.accent),
        ("partial", "Частично оплачено", "circle.lefthalf.filled", AppTheme.warm),
        ("paid", "Оплачено", "checkmark.circle.fill", AppTheme.income)
    ]
    
    private var inputCurrency: AppCurrency {
        selectedCurrency ?? currencyManager.primaryCurrency
    }
    
    private var parsedAmount: Double? {
        Double(amountText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: "."))
    }
    
    private var canSave: Bool {
        !title.isEmpty && (parsedAmount ?? 0) > 0
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Сумма долга")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(inputCurrency.symbol)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.secondary)
                            TextField("0", text: $amountText)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .keyboardType(.decimalPad)
                                .focused($focusedField, equals: .amount)
                        }
                        if let amount = parsedAmount, amount > 0 {
                            Text(currencyManager.format(amount, currencyCode: inputCurrency.code))
                                .font(.caption.weight(.medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    currencyButton
                }
                
                Section(header: Text("Информация")) {
                    TextField("Кому / за что", text: $title)
                        .focused($focusedField, equals: .title)
                }
                
                Section(header: Text("Статус оплаты")) {
                    ForEach(statuses, id: \.0) { s in
                        Button {
                            status = s.0
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(s.3.opacity(status == s.0 ? 0.15 : 0.06))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: s.2)
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(status == s.0 ? s.3 : .gray)
                                }
                                Text(s.1)
                                    .foregroundColor(.primary)
                                    .font(.subheadline.weight(status == s.0 ? .semibold : .regular))
                                Spacer()
                                if status == s.0 {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(s.3)
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text("Срок оплаты")) {
                    DatePicker("Дата", selection: $dueDate, displayedComponents: .date)
                    
                    let days = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
                    HStack {
                        Label(days >= 0 ? "Осталось" : "Просрочено на", systemImage: "clock")
                            .font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Text("\(abs(days)) дн.")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(days < 0 ? AppTheme.expense : days < 7 ? AppTheme.warm : AppTheme.teal)
                    }
                }
                
                submitButton(title: "Добавить долг", canSave: canSave, isSubmitting: isSubmitting, action: save)
            }
            .navigationTitle("Новый долг")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Отмена") { dismiss() } } }
            .sheet(isPresented: $showCurrencyPicker) { TransactionCurrencyPicker(selected: $selectedCurrency) }
        }
    }
    
    private var currencyButton: some View {
        HStack(spacing: 8) {
            Button { showCurrencyPicker = true } label: {
                HStack(spacing: 6) {
                    Text(inputCurrency.flag)
                    Text(inputCurrency.code).font(.subheadline.weight(.medium))
                    Image(systemName: "chevron.down").font(.caption2)
                }
                .foregroundColor(.primary)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(Color(.systemGray6)))
            }
            .buttonStyle(.borderless)
            
            if selectedCurrency != nil && selectedCurrency?.code != currencyManager.primaryCurrency.code {
                Button { selectedCurrency = nil } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill").font(.caption)
                        Text("Сброс").font(.caption)
                    }.foregroundColor(.secondary)
                }.buttonStyle(.borderless)
            }
        }
    }
    
    private func save() {
        guard let amount = parsedAmount, amount > 0 else { return }
        isSubmitting = true
        focusedField = nil
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        
        Task {
            do {
                let debt = Debt(id: UUID(), userId: supabaseManager.currentUser?.id ?? UUID(), title: title, amount: amount, dueDate: df.string(from: dueDate), status: status)
                try await supabaseManager.addDebt(debt)
                await MainActor.run { isSubmitting = false; onCreated(); dismiss() }
            } catch {
                await MainActor.run { isSubmitting = false }
            }
        }
    }
}

// MARK: - Add Planned Expense View

struct AddPlannedExpenseView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    let onCreated: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amountText = ""
    @State private var date = Date().addingTimeInterval(86400 * 14)
    @State private var notificationEnabled = true
    @State private var selectedCurrency: AppCurrency?
    @State private var showCurrencyPicker = false
    @State private var isSubmitting = false
    @FocusState private var focusedField: ExpenseField?
    
    private enum ExpenseField: Hashable { case title, amount }
    
    private var inputCurrency: AppCurrency {
        selectedCurrency ?? currencyManager.primaryCurrency
    }
    
    private var parsedAmount: Double? {
        Double(amountText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: "."))
    }
    
    private var canSave: Bool {
        !title.isEmpty && (parsedAmount ?? 0) > 0
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Сумма расхода")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(inputCurrency.symbol)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.secondary)
                            TextField("0", text: $amountText)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .keyboardType(.decimalPad)
                                .focused($focusedField, equals: .amount)
                        }
                        if let amount = parsedAmount, amount > 0 {
                            Text(currencyManager.format(amount, currencyCode: inputCurrency.code))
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
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(Capsule().fill(Color(.systemGray6)))
                        }
                        .buttonStyle(.borderless)
                    }
                }
                
                Section(header: Text("Описание")) {
                    TextField("Например: Оплата страховки", text: $title)
                        .focused($focusedField, equals: .title)
                }
                
                Section(header: Text("Дата и уведомление")) {
                    DatePicker("Дата расхода", selection: $date, in: Date()..., displayedComponents: .date)
                    
                    let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
                    HStack {
                        Label("Через", systemImage: "clock")
                            .font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Text("\(days) дн.")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(days < 7 ? AppTheme.warm : AppTheme.teal)
                    }
                    
                    Toggle(isOn: $notificationEnabled) {
                        Label("Напомнить", systemImage: notificationEnabled ? "bell.fill" : "bell.slash")
                            .foregroundColor(notificationEnabled ? AppTheme.teal : .secondary)
                    }
                }
                
                submitButton(title: "Добавить расход", canSave: canSave, isSubmitting: isSubmitting, action: save)
            }
            .navigationTitle("Новый расход")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Отмена") { dismiss() } } }
            .sheet(isPresented: $showCurrencyPicker) { TransactionCurrencyPicker(selected: $selectedCurrency) }
        }
    }
    
    private func save() {
        guard let amount = parsedAmount, amount > 0 else { return }
        isSubmitting = true
        focusedField = nil
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        
        Task {
            do {
                let expense = PlannedExpense(id: UUID(), userId: supabaseManager.currentUser?.id ?? UUID(), title: title, amount: amount, date: df.string(from: date), notificationEnabled: notificationEnabled)
                try await supabaseManager.addPlannedExpense(expense)
                await MainActor.run { isSubmitting = false; onCreated(); dismiss() }
            } catch {
                await MainActor.run { isSubmitting = false }
            }
        }
    }
}

// MARK: - Add Savings Goal View

struct AddSavingsGoalView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    let onCreated: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var targetAmountText = ""
    @State private var currentAmountText = ""
    @State private var monthlyText = ""
    @State private var deadline = Date().addingTimeInterval(86400 * 180)
    @State private var category = "Emergency"
    @State private var selectedCurrency: AppCurrency?
    @State private var showCurrencyPicker = false
    @State private var isSubmitting = false
    @FocusState private var focusedField: SavingsField?
    
    private enum SavingsField: Hashable { case title, target, current, monthly }
    
    private var inputCurrency: AppCurrency {
        selectedCurrency ?? currencyManager.primaryCurrency
    }
    
    private var parsedTarget: Double? {
        Double(targetAmountText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: "."))
    }
    
    private var canSave: Bool {
        !title.isEmpty && (parsedTarget ?? 0) > 0
    }
    
    private let categories: [(String, String, String)] = [
        ("Emergency", "Экстренный фонд", "cross.case.fill"),
        ("Vacation", "Отпуск", "airplane"),
        ("Purchase", "Крупная покупка", "bag.fill"),
        ("Investment", "Инвестиции", "chart.line.uptrend.xyaxis"),
        ("Education", "Образование", "graduationcap.fill"),
        ("Other", "Другое", "ellipsis.circle.fill")
    ]
    
    var body: some View {
        NavigationView {
            Form {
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
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(Capsule().fill(Color(.systemGray6)))
                        }
                        .buttonStyle(.borderless)
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Уже накоплено").font(.caption).foregroundColor(.secondary)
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
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Ежемесячный взнос").font(.caption).foregroundColor(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(inputCurrency.symbol)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.secondary)
                            TextField("0", text: $monthlyText)
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                                .keyboardType(.decimalPad)
                                .focused($focusedField, equals: .monthly)
                        }
                    }
                }
                
                Section(header: Text("Название")) {
                    TextField("Например: Экстренный фонд", text: $title)
                        .focused($focusedField, equals: .title)
                }
                
                Section(header: Text("Категория")) {
                    ForEach(categories, id: \.0) { cat in
                        Button {
                            category = cat.0
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(AppTheme.income.opacity(category == cat.0 ? 0.15 : 0.06))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: cat.2)
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(category == cat.0 ? AppTheme.income : .gray)
                                }
                                Text(cat.1)
                                    .foregroundColor(.primary)
                                    .font(.subheadline.weight(category == cat.0 ? .semibold : .regular))
                                Spacer()
                                if category == cat.0 {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AppTheme.income)
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text("Дедлайн")) {
                    DatePicker("Срок", selection: $deadline, in: Date()..., displayedComponents: .date)
                }
                
                submitButton(title: "Создать накопление", canSave: canSave, isSubmitting: isSubmitting, action: save)
            }
            .navigationTitle("Новое накопление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Отмена") { dismiss() } } }
            .sheet(isPresented: $showCurrencyPicker) { TransactionCurrencyPicker(selected: $selectedCurrency) }
        }
    }
    
    private func save() {
        guard let target = parsedTarget, target > 0 else { return }
        isSubmitting = true
        focusedField = nil
        let current = Double(currentAmountText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: ".")) ?? 0
        let monthly = Double(monthlyText.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: ".")) ?? 0
        
        Task {
            do {
                let sg = SavingsGoal(id: UUID(), userId: supabaseManager.currentUser?.id ?? UUID(), title: title, targetAmount: target, currentAmount: current, monthlyContribution: monthly, deadline: deadline, category: category, createdAt: Date())
                try await supabaseManager.addSavingsGoal(sg)
                await MainActor.run { isSubmitting = false; onCreated(); dismiss() }
            } catch {
                await MainActor.run { isSubmitting = false }
            }
        }
    }
}

// MARK: - Shared Submit Button

private func submitButton(title: String, canSave: Bool, isSubmitting: Bool, action: @escaping () -> Void) -> some View {
    Section {
        Button(action: action) {
            HStack {
                Spacer()
                if isSubmitting {
                    ProgressView().tint(.white)
                } else {
                    Text(title).fontWeight(.bold)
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

// MARK: - Add Type Picker

struct AddGoalTypePicker: View {
    @Environment(\.dismiss) private var dismiss
    
    let onSelectGoal: () -> Void
    let onSelectSavings: () -> Void
    let onSelectPlannedExpense: () -> Void
    let onSelectDebt: () -> Void
    
    var body: some View {
        NavigationView {
            List {
                addTypeRow(icon: "target", title: "Финансовая цель", subtitle: "Копить на конкретную цель", color: AppTheme.accent) {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onSelectGoal() }
                }
                addTypeRow(icon: "leaf.fill", title: "Накопление", subtitle: "Сбережения с ежемесячным взносом", color: AppTheme.income) {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onSelectSavings() }
                }
                addTypeRow(icon: "calendar.badge.clock", title: "Запланированный расход", subtitle: "Предстоящая крупная трата", color: AppTheme.warm) {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onSelectPlannedExpense() }
                }
                addTypeRow(icon: "creditcard.fill", title: "Долг", subtitle: "Задолженность или рассрочка", color: AppTheme.expense) {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onSelectDebt() }
                }
            }
            .navigationTitle("Что добавить?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
            }
        }
    }
    
    private func addTypeRow(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.12))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundColor(color)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.body.weight(.semibold)).foregroundColor(.primary)
                    Text(subtitle).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold)).foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
    }
}
