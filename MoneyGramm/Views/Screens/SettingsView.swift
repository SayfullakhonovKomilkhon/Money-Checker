//
//  SettingsView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var showEditProfile = false
    @State private var showSignOutAlert = false
    @State private var showExportSuccess = false
    @State private var isExporting = false
    @State private var showRegisterView = false
    @State private var showLoginView = false
    
    var body: some View {
        NavigationView {
            List {
                // Профиль пользователя
                profileSection
                
                // Аккаунт (всегда показываем для демо-режима и неавторизованных пользователей)
                accountSection
                

                
                // Данные и экспорт
                dataSection
                
                // Информация о приложении
                appInfoSection
                
                // Выход
                signOutSection
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
            }
            .sheet(isPresented: $showRegisterView) {
                RegisterView()
            }
            .sheet(isPresented: $showLoginView) {
                SettingsLoginView()
            }
            .alert(supabaseManager.isDemoMode ? "Выйти из демо-режима?" : "Выйти из аккаунта?", isPresented: $showSignOutAlert) {
                Button("Отмена", role: .cancel) { }
                Button("Выйти", role: .destructive) {
                    signOut()
                }
            } message: {
                Text(supabaseManager.isDemoMode ? "Вы уверены, что хотите выйти из демо-режима? Все данные будут потеряны." : "Вы уверены, что хотите выйти из своего аккаунта?")
            }
            .alert("Экспорт завершен!", isPresented: $showExportSuccess) {
                Button("OK") { }
            } message: {
                Text("Данные о транзакциях успешно экспортированы в файл CSV")
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var profileSection: some View {
        Section {
            HStack(spacing: 16) {
                // Аватар
                AsyncImage(url: supabaseManager.currentUser?.avatarDisplayURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .foregroundColor(.gray)
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
                
                // Информация о пользователе
                VStack(alignment: .leading, spacing: 4) {
                    Text(supabaseManager.currentUser?.displayName ?? "Гость")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if supabaseManager.isDemoMode {
                        Text("Демо-режим")
                            .font(.caption)
                            .foregroundColor(.orange)
                    } else if supabaseManager.isAuthenticated {
                        Text("Редактировать профиль")
                            .font(.caption)
                            .foregroundColor(.blue)
                    } else {
                        Text("Войдите в аккаунт")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if supabaseManager.isDemoMode {
                    // В демо-режиме показываем секцию аккаунта
                    // (уже отображается в списке)
                } else if supabaseManager.isAuthenticated {
                    showEditProfile = true
                } else {
                    // Если пользователь не авторизован, показываем секцию входа
                    showLoginView = true
                }
            }
        } header: {
            Text("Профиль")
        }
    }
    
    private var accountSection: some View {
        Section {
            // Войти в аккаунт (показываем если пользователь не авторизован ИЛИ в демо-режиме)
            if !supabaseManager.isAuthenticated || supabaseManager.isDemoMode {
                HStack {
                    Image(systemName: "person.circle")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Войти в аккаунт")
                            .font(.subheadline)
                        
                        Text("Войти с существующим аккаунтом")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    showLoginView = true
                }
                
                // Создать новый аккаунт
                HStack {
                    Image(systemName: "person.badge.plus")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Создать аккаунт")
                            .font(.subheadline)
                        
                        Text("Зарегистрироваться для сохранения данных")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    showRegisterView = true
                }
            }
            
            // Информация о демо-режиме
            if supabaseManager.isDemoMode {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.orange)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Демо-режим")
                            .font(.subheadline)
                        
                        Text("Данные сохраняются локально")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(.top, 8)
                
                // Кнопка для сброса демо-режима (для тестирования)
                Button(action: {
                    supabaseManager.currentUser = nil
                    supabaseManager.isAuthenticated = false
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        Text("Сбросить демо-режим")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                        
                        Spacer()
                    }
                }
            }
        } header: {
            Text("Аккаунт")
        } footer: {
            if supabaseManager.isDemoMode {
                Text("В демо-режиме ваши данные сохраняются только на устройстве. Создайте аккаунт для синхронизации между устройствами.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else if !supabaseManager.isAuthenticated {
                Text("Создайте аккаунт для сохранения и синхронизации ваших данных между устройствами.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text("Ваши данные синхронизируются между устройствами.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var dataSection: some View {
        Section {
            // Экспорт транзакций
            HStack {
                Image(systemName: "square.and.arrow.up")
                    .foregroundColor(.blue)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Экспорт транзакций")
                        .font(.subheadline)
                    
                    Text("Сохранить данные в CSV файл")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isExporting {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                Task {
                    await exportTransactions()
                }
            }
            .disabled(isExporting)
            
            // Резервное копирование
            HStack {
                Image(systemName: "icloud.and.arrow.up")
                    .foregroundColor(.green)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Резервное копирование")
                        .font(.subheadline)
                    
                    Text("Синхронизация с iCloud")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Toggle("", isOn: .constant(true))
                    .disabled(true)
            }
            
            // Очистить кэш
            HStack {
                Image(systemName: "trash")
                    .foregroundColor(.orange)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Очистить кэш")
                        .font(.subheadline)
                    
                    Text("Освободить место на устройстве") 
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                clearCache()
            }
            
        } header: {
            Text("Данные")
        }
    }
    
    private var appInfoSection: some View {
        Section {
            // Версия приложения
            HStack {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue)
                    .frame(width: 24)
                
                Text("Версия")
                    .font(.subheadline)
                
                Spacer()
                
                Text("1.0.0")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // Политика конфиденциальности
            HStack {
                Image(systemName: "hand.raised")
                    .foregroundColor(.purple)
                    .frame(width: 24)
                
                Text("Политика конфиденциальности")
                    .font(.subheadline)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                openPrivacyPolicy()
            }
            
            // Поддержка
            HStack {
                Image(systemName: "questionmark.circle")
                    .foregroundColor(.teal)
                    .frame(width: 24)
                
                Text("Поддержка")
                    .font(.subheadline)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                contactSupport()
            }
            
            // Оценить приложение
            HStack {
                Image(systemName: "star")
                    .foregroundColor(.yellow)
                    .frame(width: 24)
                
                Text("Оценить приложение")
                    .font(.subheadline)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                rateApp()
            }
            
        } header: {
            Text("О приложении")
        }
    }
    
    private var signOutSection: some View {
        Section {
            Button(action: { showSignOutAlert = true }) {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.red)
                        .frame(width: 24)
                    
                    Text(supabaseManager.isDemoMode ? "Выйти из демо-режима" : "Выйти")
                        .font(.subheadline)
                        .foregroundColor(.red)
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Actions
    private func signOut() {
        Task {
            do {
                try await supabaseManager.signOut()
            } catch {
                print("Error signing out: \(error)")
            }
        }
    }
    
    private func exportTransactions() async {
        isExporting = true
        defer { isExporting = false }
        
        let transactions = await supabaseManager.fetchTransactions()
        let csvString = generateCSV(from: transactions)
        
        let fileManager = FileManager.default
        let docsDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = docsDir.appendingPathComponent("transactions.csv")
        
        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            
            showExportSuccess = true
            
            // Показать Share Sheet
            shareFile(url: fileURL)
            
        } catch {
            print("Error exporting transactions: \(error)")
        }
    }
    
    private func generateCSV(from transactions: [Transaction]) -> String {
        var csv = "Дата,Тип,Категория,Описание,Сумма\n"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        for transaction in transactions {
            let date = formatter.string(from: transaction.transactionDate)
            let type = transaction.transactionType.displayName
            let category = "Категория" // Временно, так как у нас нет прямой связи с категорией
            let description = transaction.description
            let amount = transaction.amount
            csv += "\(date),\(type),\(category),\"\(description)\",\(amount)\n"
        }
        
        return csv
    }
    
    private func shareFile(url: URL) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return
        }
        
        let activityViewController = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        
        // Для iPad
        if let popoverController = activityViewController.popoverPresentationController {
            popoverController.sourceView = rootViewController.view
            popoverController.sourceRect = CGRect(x: rootViewController.view.bounds.midX, y: rootViewController.view.bounds.midY, width: 0, height: 0)
            popoverController.permittedArrowDirections = []
        }
        
        rootViewController.present(activityViewController, animated: true, completion: nil)
    }
    
    private func clearCache() {
        // Логика очистки кэша
        print("Кэш очищен")
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://example.com/privacy") {
            UIApplication.shared.open(url)
        }
    }
    
    private func contactSupport() {
        if let url = URL(string: "mailto:support@example.com") {
            UIApplication.shared.open(url)
        }
    }
    
    private func rateApp() {
        // TODO: Открыть страницу оценки в App Store
        print("Rate app")
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var fullName: String
    @State private var avatarUrl: String
    @State private var isSaving = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    init() {
        _fullName = State(initialValue: SupabaseManager.shared.currentUser?.fullName ?? "")
        _avatarUrl = State(initialValue: SupabaseManager.shared.currentUser?.avatarUrl ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Личная информация") {
                    TextField("Полное имя", text: $fullName)
                        .disabled(isSaving)
                    
                    TextField("URL аватара", text: $avatarUrl)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .disabled(isSaving)
                        .placeholder(when: avatarUrl.isEmpty) {
                            Text("https://example.com/avatar.jpg")
                                .foregroundColor(.secondary)
                        }
                }
                
                Section {
                    Text("Аватар будет загружен из указанного URL. Убедитесь, что ссылка корректная и изображение доступно.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Редактировать профиль")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") { dismiss() }
                        .disabled(isSaving)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        saveProfile()
                    }
                    .disabled(isSaving || fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .overlay {
                if isSaving {
                    VStack {
                        ProgressView()
                        Text("Сохранение...")
                    }
                    .padding()
                    .background(.thinMaterial)
                    .cornerRadius(12)
                }
            }
            .alert("Ошибка", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func saveProfile() {
        let trimmedName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAvatarUrl = avatarUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            alertMessage = "Имя не может быть пустым"
            showAlert = true
            return
        }
        
        isSaving = true
        Task {
            defer { isSaving = false }
            do {
                try await supabaseManager.updateUserProfile(
                    fullName: trimmedName,
                    avatarUrl: trimmedAvatarUrl.isEmpty ? nil : trimmedAvatarUrl
                )
                dismiss()
            } catch {
                alertMessage = "Ошибка сохранения: \(error.localizedDescription)"
                showAlert = true
            }
        }
    }
}

// MARK: - Placeholder Extension
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Register View
struct RegisterView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var fullName = ""
    @State private var isLoading = false
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var showSuccess = false
    @State private var showLoginView = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Заголовок
                VStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 50))
                        .foregroundColor(.green)
                    
                    Text("Создать аккаунт")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Зарегистрируйтесь для сохранения ваших данных")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                // Форма регистрации
                VStack(spacing: 16) {
                    TextField("Полное имя", text: $fullName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.words)
                        .disabled(isLoading)
                    
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .disabled(isLoading)
                    
                    SecureField("Пароль", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .disabled(isLoading)
                    
                    SecureField("Подтвердите пароль", text: $confirmPassword)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .disabled(isLoading)
                    
                    // Индикатор силы пароля
                    if !password.isEmpty {
                        PasswordStrengthView(password: password)
                    }
                    
                    Button(action: {
                        handleRegister()
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            }
                            Text("Создать аккаунт")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFormValid ? Color.green : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(!isFormValid || isLoading)
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Ссылка на вход
                VStack(spacing: 8) {
                    Text("Уже есть аккаунт?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button("Войти в аккаунт") {
                        showLoginView = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
                .padding(.bottom, 8)
                
                // Условия использования
                VStack(spacing: 8) {
                    Text("Создавая аккаунт, вы соглашаетесь с")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 4) {
                        Button("Условиями использования") {
                            // Открыть условия использования
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                        
                        Text("и")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Button("Политикой конфиденциальности") {
                            // Открыть политику конфиденциальности
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Регистрация")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") { dismiss() }
                }
            }
            .alert("Ошибка", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
            .alert("Успешно!", isPresented: $showSuccess) {
                Button("OK") { 
                    dismiss()
                }
            } message: {
                Text("Аккаунт успешно создан! Теперь вы можете войти в систему.")
            }
            .sheet(isPresented: $showLoginView) {
                SettingsLoginView()
            }
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && 
        !password.isEmpty && 
        !fullName.isEmpty && 
        password == confirmPassword && 
        password.count >= 6 &&
        email.contains("@")
    }
    
    private func handleRegister() {
        isLoading = true
        Task {
            do {
                try await supabaseManager.signUp(email: email, password: password, fullName: fullName)
                showSuccess = true
            } catch {
                alertMessage = error.localizedDescription
                showAlert = true
            }
            isLoading = false
        }
    }
}

// MARK: - Password Strength View
struct PasswordStrengthView: View {
    let password: String
    
    private var strength: PasswordStrength {
        var score = 0
        
        if password.count >= 8 { score += 1 }
        if password.range(of: "[A-Z]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[a-z]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[0-9]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil { score += 1 }
        
        switch score {
        case 0...1: return .weak
        case 2...3: return .medium
        case 4...5: return .strong
        default: return .weak
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Сила пароля:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(strength.displayName)
                    .font(.caption)
                    .foregroundColor(strength.color)
                    .fontWeight(.medium)
            }
            
            HStack(spacing: 2) {
                ForEach(0..<5) { index in
                    Rectangle()
                        .fill(index < strength.score ? strength.color : Color.gray.opacity(0.3))
                        .frame(height: 4)
                        .cornerRadius(2)
                }
            }
        }
    }
}

enum PasswordStrength {
    case weak, medium, strong
    
    var score: Int {
        switch self {
        case .weak: return 1
        case .medium: return 3
        case .strong: return 5
        }
    }
    
    var color: Color {
        switch self {
        case .weak: return .red
        case .medium: return .orange
        case .strong: return .green
        }
    }
    
    var displayName: String {
        switch self {
        case .weak: return "Слабый"
        case .medium: return "Средний"
        case .strong: return "Сильный"
        }
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let csvFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter
    }()
    
    static let fileNameFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        return formatter
    }()
}

// MARK: - Settings Login View
struct SettingsLoginView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var showSuccess = false
    @State private var showRegisterView = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Заголовок
                VStack(spacing: 8) {
                    Image(systemName: "person.circle")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Войти в аккаунт")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Введите данные для входа в существующий аккаунт")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                // Форма входа
                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .disabled(isLoading)
                    
                    SecureField("Пароль", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .disabled(isLoading)
                    
                    // Забыли пароль?
                    HStack {
                        Spacer()
                        Button("Забыли пароль?") {
                            // TODO: Реализовать восстановление пароля
                            alertMessage = "Функция восстановления пароля будет доступна в следующем обновлении"
                            showAlert = true
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        handleLogin()
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            }
                            Text("Войти")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFormValid ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(!isFormValid || isLoading)
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Ссылка на регистрацию
                VStack(spacing: 8) {
                    Text("Нет аккаунта?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button("Создать аккаунт") {
                        showRegisterView = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .disabled(isLoading)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Вход")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                    .disabled(isLoading)
                }
            }
            .alert("Ошибка", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
            .alert("Успешно!", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Вы успешно вошли в аккаунт")
            }
            .sheet(isPresented: $showRegisterView) {
                RegisterView()
            }
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty && email.contains("@")
    }
    
    private func handleLogin() {
        guard isFormValid else { return }
        
        isLoading = true
        
        Task {
            do {
                try await supabaseManager.signIn(email: email, password: password)
                
                await MainActor.run {
                    isLoading = false
                    showSuccess = true
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    alertMessage = "Ошибка входа: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}

#Preview {
    SettingsView()
} 
