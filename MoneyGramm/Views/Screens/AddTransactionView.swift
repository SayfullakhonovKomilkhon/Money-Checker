//
//  AddTransactionView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct AddTransactionView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var amount: String = ""
    @State private var selectedType: TransactionType = .expense
    @State private var selectedCategory: Category?
    @State private var categories: [Category] = []
    @State private var description: String = ""
    @State private var showNewCategorySheet = false
    @State private var showSuccessAlert = false
    @State private var isSubmitting = false
    @Environment(\.dismiss) private var dismiss
    // @FocusState is a property wrapper that manages keyboard focus in SwiftUI
    // It allows us to programmatically control which text field has focus
    // The Field enum defines which fields can receive focus
    // When focusedField is set to .amount, the amount field gets focus
    // When set to .description, the description field gets focus
    // When set to nil, no field has focus (keyboard is dismissed)

    private enum Field: Hashable {
        case amount, description
    }
    @FocusState private var focusedField: Field?
    
    var body: some View {
        NavigationView {
            Form {
                // Amount and Type Section
                Section(header: Text("Сумма и тип")) {
                    TextField("0.00", text: $amount)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .keyboardType(.decimalPad)
                        .focused($focusedField, equals: .amount)
                    
                    Picker("Тип транзакции", selection: $selectedType) {
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                // Category Section
                Section(header: Text("Категория")) {
                    NavigationLink(destination: SelectCategoryView(selectedCategory: $selectedCategory, transactionType: selectedType)) {
                        HStack {
                            if let category = selectedCategory {
                                Image(systemName: category.icon)
                                    .foregroundColor(category.colorValue)
                                Text(category.name)
                            } else {
                                Text("Выберите категорию")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                
                // Description Section
                Section(header: Text("Описание")) {
                    TextField("Например: Обед в кафе", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                        .focused($focusedField, equals: .description)
                }
                
                // Submit Button
                Section {
                    Button(action: submitTransaction) {
                        HStack {
                            Spacer()
                            if isSubmitting {
                                ProgressView()
                            } else {
                                Text("Добавить транзакцию")
                            }
                            Spacer()
                        }
                    }
                    .disabled(!canProceed || isSubmitting)
                    .foregroundColor(.white)
                    .listRowBackground(canProceed ? Color.blue : Color(.systemGray4))
                }
            }
            .navigationTitle("Новая транзакция")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Отмена") { dismiss() }
                }
            }
            .alert("Транзакция добавлена!", isPresented: $showSuccessAlert) {
                Button("OK") {
                    resetForm()
                }
            }
        }
    }
    
    private var canProceed: Bool {
        !amount.isEmpty && Double(amount) != nil && Double(amount)! > 0 && selectedCategory != nil && !description.isEmpty
    }
    
    private func submitTransaction() {
        guard let category = selectedCategory,
              let amountValue = Double(amount) else { return }
        
        isSubmitting = true
        focusedField = nil // Dismiss the keyboard
        
        let transaction = Transaction(
            id: UUID(),
            userId: UUID(), // Will be replaced in SupabaseManager
            categoryId: category.id,
            amount: Double(amountValue),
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
                    showSuccessAlert = true
                    DataRefreshManager.shared.notifyTransactionAdded()
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    print("Error adding transaction: \(error)")
                }
            }
        }
    }
    
    private func resetForm() {
        amount = ""
        selectedCategory = nil
        description = ""
    }
}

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
                }
            }
            
            Section(header: Text("Выберите категорию")) {
                ForEach(filteredCategories) { category in
                    Button(action: {
                        selectedCategory = category
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: category.icon)
                                .foregroundColor(category.colorValue)
                            Text(category.name)
                            Spacer()
                            if selectedCategory?.id == category.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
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
                categories.append(newCategory)
                selectedCategory = newCategory
                dismiss()
            }
        }
        .task {
            await loadCategories()
        }
    }
    
    private var filteredCategories: [Category] {
        // Here you can add logic to filter categories based on transactionType
        return categories
    }
    
    private func loadCategories() async {
        // В демо-режиме используем статические категории
        categories = [
            Category(id: UUID(), userId: UUID(), name: "Продукты", icon: "cart.fill", color: "#FF6B6B", createdAt: Date()),
            Category(id: UUID(), userId: UUID(), name: "Транспорт", icon: "car.fill", color: "#4ECDC4", createdAt: Date()),
            Category(id: UUID(), userId: UUID(), name: "Развлечения", icon: "gamecontroller.fill", color: "#45B7D1", createdAt: Date()),
            Category(id: UUID(), userId: UUID(), name: "Здоровье", icon: "heart.fill", color: "#96CEB4", createdAt: Date()),
            Category(id: UUID(), userId: UUID(), name: "Образование", icon: "book.fill", color: "#FECA57", createdAt: Date())
        ]
    }
}

struct NewCategoryView: View {
    let selectedType: TransactionType
    let onCategoryCreated: (Category) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedIcon = "tag.fill"
    @State private var selectedColor = "#FF6B6B"
    
    private let availableIcons = [
        "tag.fill", "house.fill", "car.fill", "fork.knife", "gamecontroller.fill",
        "heart.fill", "book.fill", "music.note", "phone.fill", "camera.fill"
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
                                    .foregroundColor(selectedIcon == icon ? .white : .blue)
                                    .frame(width: 40, height: 40)
                                    .background(selectedIcon == icon ? Color.blue : Color.blue.opacity(0.1))
                                    .clipShape(Circle())
                            }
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
                                        Circle()
                                            .stroke(selectedColor == color ? Color.primary : Color.clear, lineWidth: 3)
                                    )
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Новая категория")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        let newCategory = Category(
                            id: UUID(),
                            userId: UUID(),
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