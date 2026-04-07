import SwiftUI

struct AddTransactionView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    @State private var amountText: String = ""
    @State private var selectedType: TransactionType = .expense
    @State private var selectedCategory: Category?
    @State private var categories: [Category] = []
    @State private var description: String = ""
    @State private var showNewCategorySheet = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var selectedCurrency: AppCurrency?
    @State private var showCurrencyPicker = false
    @Environment(\.dismiss) private var dismiss

    private enum Field: Hashable {
        case amount, description
    }
    @FocusState private var focusedField: Field?
    
    private var inputCurrency: AppCurrency {
        selectedCurrency ?? currencyManager.primaryCurrency
    }
    
    private var parsedAmount: Double? {
        let cleaned = amountText
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }
    
    private var formattedPreview: String? {
        guard let amount = parsedAmount, amount > 0 else { return nil }
        return currencyManager.format(amount, currencyCode: inputCurrency.code)
    }
    
    private var convertedAmount: Double? {
        guard let amount = parsedAmount, amount > 0 else { return nil }
        if inputCurrency.code == currencyManager.primaryCurrency.code { return nil }
        return currencyManager.convertToPrimary(amount, from: inputCurrency.code)
    }
    
    var body: some View {
        NavigationView {
            Form {
                amountSection
                categorySection
                descriptionSection
                submitSection
            }
            .navigationTitle("Новая транзакция")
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
    
    // MARK: - Amount Section
    
    private var amountSection: some View {
        Section(header: Text("Сумма и тип")) {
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
                
                if let preview = formattedPreview {
                    Text(preview)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                }
                
                if let converted = convertedAmount {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.caption2)
                            .foregroundColor(AppTheme.teal)
                        
                        Text("≈ \(currencyManager.format(converted))")
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.teal)
                    }
                }
            }
            
            HStack(spacing: 8) {
                Button {
                    showCurrencyPicker = true
                } label: {
                    HStack(spacing: 6) {
                        Text(inputCurrency.flag)
                        Text(inputCurrency.code)
                            .font(.subheadline.weight(.medium))
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .foregroundColor(.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(Color(.systemGray6))
                    )
                }
                .buttonStyle(.borderless)
                
                if selectedCurrency != nil && selectedCurrency?.code != currencyManager.primaryCurrency.code {
                    Button {
                        selectedCurrency = nil
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption)
                            Text("Сброс")
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            Picker("Тип транзакции", selection: $selectedType) {
                ForEach(TransactionType.allCases, id: \.self) { type in
                    Text(type.displayName).tag(type)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
    }
    
    private var categorySection: some View {
        Section(header: Text("Категория")) {
            NavigationLink(destination: SelectCategoryView(selectedCategory: $selectedCategory, transactionType: selectedType)) {
                HStack {
                    if let category = selectedCategory {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(category.colorValue.opacity(0.12))
                                .frame(width: 32, height: 32)
                            Image(systemName: category.icon)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(category.colorValue)
                        }
                        Text(category.name)
                    } else {
                        Text("Выберите категорию")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
    
    private var descriptionSection: some View {
        Section(header: Text("Описание")) {
            TextField("Например: Обед в кафе", text: $description, axis: .vertical)
                .lineLimit(3...6)
                .focused($focusedField, equals: .description)
        }
    }
    
    private var submitSection: some View {
        Section {
            Button(action: submitTransaction) {
                HStack {
                    Spacer()
                    if isSubmitting {
                        ProgressView().tint(.white)
                    } else {
                        Text("Добавить транзакцию")
                            .fontWeight(.bold)
                    }
                    Spacer()
                }
            }
            .disabled(!canProceed || isSubmitting)
            .foregroundColor(.white)
            .listRowBackground(
                canProceed
                    ? AnyView(AppTheme.primaryGradient)
                    : AnyView(Color(.systemGray4))
            )
        }
    }
    
    private var canProceed: Bool {
        guard let amount = parsedAmount else { return false }
        return amount > 0 && selectedCategory != nil && !description.isEmpty
    }
    
    private func submitTransaction() {
        guard let category = selectedCategory,
              let amount = parsedAmount, amount > 0 else { return }
        
        let finalAmount: Double
        if inputCurrency.code != currencyManager.primaryCurrency.code {
            finalAmount = currencyManager.convertToPrimary(amount, from: inputCurrency.code)
        } else {
            finalAmount = amount
        }
        
        isSubmitting = true
        focusedField = nil
        
        let transaction = Transaction(
            id: UUID(),
            userId: UUID(),
            categoryId: category.id,
            amount: finalAmount,
            description: description,
            transactionDate: Date(),
            transactionType: selectedType,
            inputMethod: .manual,
            createdAt: Date()
        )
        
        Task {
            do {
                try await supabaseManager.addTransaction(transaction)
                await MainActor.run {
                    isSubmitting = false
                    DataRefreshManager.shared.notifyTransactionAdded()
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    errorMessage = "Ошибка: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Transaction Currency Picker

struct TransactionCurrencyPicker: View {
    @Binding var selected: AppCurrency?
    @StateObject private var currencyManager = CurrencyManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField("Поиск валюты...", text: $searchText)
                    }
                }
                
                Section("Ваша валюта") {
                    currencyRow(currencyManager.primaryCurrency, isPrimary: true)
                }
                
                Section("Другие валюты") {
                    ForEach(filteredCurrencies) { currency in
                        currencyRow(currency, isPrimary: false)
                    }
                }
            }
            .navigationTitle("Валюта операции")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }
    
    private func currencyRow(_ currency: AppCurrency, isPrimary: Bool) -> some View {
        Button {
            if isPrimary {
                selected = nil
            } else {
                selected = currency
            }
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Text(currency.flag).font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(currency.code)
                        .font(.headline).foregroundColor(.primary)
                    Text(currency.name)
                        .font(.caption).foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let rate = currencyManager.rates[currency.code], currency.code != "USD" {
                    Text("1 USD = \(String(format: rate < 10 ? "%.4f" : "%.2f", rate))")
                        .font(.caption2).foregroundColor(.secondary)
                }
                
                let isSelected = isPrimary ? (selected == nil) : (selected?.code == currency.code)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.income)
                }
            }
        }
    }
    
    private var filteredCurrencies: [AppCurrency] {
        let list = AppCurrency.all.filter { $0.code != currencyManager.primaryCurrency.code }
        if searchText.isEmpty { return list }
        let q = searchText.lowercased()
        return list.filter { $0.code.lowercased().contains(q) || $0.name.lowercased().contains(q) }
    }
}

// MARK: - Select Category

struct SelectCategoryView: View {
    @Binding var selectedCategory: Category?
    let transactionType: TransactionType
    
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var categories: [Category] = []
    @State private var showNewCategorySheet = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            Section {
                Button(action: { showNewCategorySheet = true }) {
                    Label("Создать новую категорию", systemImage: "plus.circle.fill")
                        .foregroundColor(AppTheme.income)
                }
            }
            
            Section(header: Text("Выберите категорию")) {
                ForEach(filteredCategories) { category in
                    Button(action: {
                        selectedCategory = category
                        dismiss()
                    }) {
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(category.colorValue.opacity(0.12))
                                    .frame(width: 32, height: 32)
                                Image(systemName: category.icon)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(category.colorValue)
                            }
                            Text(category.name)
                            Spacer()
                            if selectedCategory?.id == category.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(AppTheme.income)
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
            }
        }
        .navigationTitle("Категории")
        .sheet(isPresented: $showNewCategorySheet) {
            NewCategoryView(selectedType: transactionType) { newCategory in
                Task {
                    try? await supabaseManager.addCategory(newCategory)
                    categories = await supabaseManager.fetchCategories()
                }
                selectedCategory = newCategory
                dismiss()
            }
        }
        .task { await loadCategories() }
    }
    
    private var filteredCategories: [Category] { categories }
    
    private func loadCategories() async {
        categories = await supabaseManager.fetchCategories()
    }
}

// MARK: - New Category

struct NewCategoryView: View {
    let selectedType: TransactionType
    let onCategoryCreated: (Category) -> Void
    
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedIcon = "tag.fill"
    @State private var selectedColor = "#FF6B6B"
    
    private let availableIcons = [
        "tag.fill", "house.fill", "car.fill", "fork.knife", "gamecontroller.fill",
        "heart.fill", "book.fill", "music.note", "phone.fill", "camera.fill",
        "cup.and.saucer.fill", "tshirt.fill", "airplane", "gift.fill", "creditcard.fill",
        "stethoscope", "graduationcap.fill", "dumbbell.fill", "pawprint.fill", "leaf.fill"
    ]
    
    private let availableColors = [
        "#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4", "#FECA57",
        "#B06AB3", "#2ECC71", "#3498DB", "#E74C3C", "#F39C12"
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Название категории") {
                    TextField("Введите название", text: $name)
                }
                
                Section("Иконка") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(availableIcons, id: \.self) { icon in
                            Button(action: { selectedIcon = icon }) {
                                Image(systemName: icon)
                                    .font(.title2)
                                    .foregroundColor(selectedIcon == icon ? .white : AppTheme.accent)
                                    .frame(width: 40, height: 40)
                                    .background(selectedIcon == icon ? AppTheme.accent : AppTheme.accent.opacity(0.1))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Цвет") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(availableColors, id: \.self) { color in
                            Button(action: { selectedColor = color }) {
                                Circle()
                                    .fill(Color(hex: color))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle().stroke(selectedColor == color ? Color.primary : Color.clear, lineWidth: 3)
                                    )
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Новая категория")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        let newCategory = Category(
                            id: UUID(),
                            userId: supabaseManager.currentUser?.id,
                            name: name,
                            icon: selectedIcon,
                            color: selectedColor,
                            createdAt: Date()
                        )
                        onCategoryCreated(newCategory)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddTransactionView()
}
