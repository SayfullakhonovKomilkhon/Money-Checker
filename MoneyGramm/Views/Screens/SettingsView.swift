import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    @State private var showEditProfile = false
    @State private var showSignOutAlert = false
    @State private var showExportSuccess = false
    @State private var isExporting = false
    @State private var showRegisterView = false
    @State private var showLoginView = false
    @State private var showCurrencyPicker = false
    
    var body: some View {
        NavigationView {
            List {
                profileSection
                currencySection
                accountSection
                dataSection
                appInfoSection
                signOutSection
            }
            .listStyle(.insetGrouped)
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
                Button("Выйти", role: .destructive) { signOut() }
            } message: {
                Text(supabaseManager.isDemoMode ? "Вы уверены, что хотите выйти из демо-режима? Все данные будут потеряны." : "Вы уверены, что хотите выйти из своего аккаунта?")
            }
            .alert("Экспорт завершен!", isPresented: $showExportSuccess) {
                Button("OK") { }
            } message: {
                Text("Данные о транзакциях успешно экспортированы в файл CSV")
            }
            .sheet(isPresented: $showCurrencyPicker) {
                CurrencySettingsView()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var currencySection: some View {
        Section {
            Button {
                showCurrencyPicker = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(AppTheme.income.opacity(0.12))
                            .frame(width: 28, height: 28)
                        Text(currencyManager.primaryCurrency.flag)
                            .font(.caption)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Валюта")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        Text(currencyManager.primaryCurrency.code + " — " + currencyManager.primaryCurrency.name)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(currencyManager.primaryCurrency.symbol)
                        .font(.headline)
                        .foregroundColor(AppTheme.income)
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
        } header: {
            Text("Валюта")
        }
    }
    
    private var profileSection: some View {
        Section {
            HStack(spacing: 16) {
                AsyncImage(url: supabaseManager.currentUser?.avatarDisplayURL) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    LinearGradient(colors: [AppTheme.accent.opacity(0.6), AppTheme.teal.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .overlay(
                            Text(String((supabaseManager.currentUser?.displayName ?? "G").prefix(1)))
                                .font(.title3.weight(.bold))
                                .foregroundColor(.white)
                        )
                }
                .frame(width: 56, height: 56)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(supabaseManager.currentUser?.displayName ?? "Гость")
                        .font(.headline.weight(.semibold))
                    
                    if supabaseManager.isDemoMode {
                        Label("Демо-режим", systemImage: "play.circle.fill")
                            .font(.caption)
                            .foregroundColor(AppTheme.warm)
                    } else if supabaseManager.isAuthenticated {
                        Text("Редактировать профиль")
                            .font(.caption)
                            .foregroundColor(AppTheme.teal)
                    } else {
                        Text("Войдите в аккаунт")
                            .font(.caption)
                            .foregroundColor(AppTheme.teal)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if supabaseManager.isDemoMode { }
                else if supabaseManager.isAuthenticated { showEditProfile = true }
                else { showLoginView = true }
            }
        } header: {
            Text("Профиль")
        }
    }
    
    private var accountSection: some View {
        Section {
            if !supabaseManager.isAuthenticated || supabaseManager.isDemoMode {
                SettingsRow(icon: "person.circle", color: AppTheme.accent, title: "Войти в аккаунт", subtitle: "Войти с существующим аккаунтом") {
                    showLoginView = true
                }
                
                SettingsRow(icon: "person.badge.plus", color: AppTheme.income, title: "Создать аккаунт", subtitle: "Зарегистрироваться для сохранения данных") {
                    showRegisterView = true
                }
            }
            
            if supabaseManager.isDemoMode {
                SettingsRow(icon: "info.circle", color: AppTheme.warm, title: "Демо-режим", subtitle: "Данные сохраняются локально", showChevron: false) { }
                
                Button(action: {
                    supabaseManager.currentUser = nil
                    supabaseManager.isAuthenticated = false
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(AppTheme.teal)
                            .frame(width: 24)
                        Text("Сбросить демо-режим")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.teal)
                        Spacer()
                    }
                }
            }
        } header: {
            Text("Аккаунт")
        } footer: {
            if supabaseManager.isDemoMode {
                Text("В демо-режиме ваши данные сохраняются только на устройстве. Создайте аккаунт для синхронизации между устройствами.")
            } else if !supabaseManager.isAuthenticated {
                Text("Создайте аккаунт для сохранения и синхронизации ваших данных между устройствами.")
            } else {
                Text("Ваши данные синхронизируются между устройствами.")
            }
        }
    }
    
    private var dataSection: some View {
        Section {
            SettingsRow(icon: "square.and.arrow.up", color: AppTheme.accent, title: "Экспорт транзакций", subtitle: "Сохранить данные в CSV файл") {
                Task { await exportTransactions() }
            }
            
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(AppTheme.income.opacity(0.12)).frame(width: 28, height: 28)
                    Image(systemName: "icloud.and.arrow.up").font(.caption.weight(.semibold)).foregroundColor(AppTheme.income)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Резервное копирование").font(.subheadline)
                    Text("Синхронизация с iCloud").font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Toggle("", isOn: .constant(true)).disabled(true)
            }
            
            SettingsRow(icon: "trash", color: AppTheme.warm, title: "Очистить кэш", subtitle: "Освободить место на устройстве") {
                clearCache()
            }
        } header: {
            Text("Данные")
        }
    }
    
    private var appInfoSection: some View {
        Section {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(AppTheme.accent.opacity(0.12)).frame(width: 28, height: 28)
                    Image(systemName: "info.circle").font(.caption.weight(.semibold)).foregroundColor(AppTheme.accent)
                }
                Text("Версия").font(.subheadline)
                Spacer()
                Text("1.0.0").font(.subheadline).foregroundColor(.secondary)
            }
            
            SettingsRow(icon: "hand.raised", color: Color.purple, title: "Политика конфиденциальности") {
                openPrivacyPolicy()
            }
            
            SettingsRow(icon: "questionmark.circle", color: AppTheme.teal, title: "Поддержка") {
                contactSupport()
            }
            
            SettingsRow(icon: "star.fill", color: AppTheme.warm, title: "Оценить приложение") {
                rateApp()
            }
        } header: {
            Text("О приложении")
        }
    }
    
    private var signOutSection: some View {
        Section {
            Button(action: { showSignOutAlert = true }) {
                HStack(spacing: 10) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(AppTheme.expense)
                        .frame(width: 24)
                    Text(supabaseManager.isDemoMode ? "Выйти из демо-режима" : "Выйти")
                        .font(.subheadline).foregroundColor(AppTheme.expense)
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Actions
    private func signOut() {
        Task {
            do { try await supabaseManager.signOut() }
            catch { print("Error signing out: \(error)") }
        }
    }
    
    private func exportTransactions() async {
        isExporting = true
        defer { isExporting = false }
        let transactions = await supabaseManager.fetchTransactions()
        let csvString = generateCSV(from: transactions)
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = docsDir.appendingPathComponent("transactions.csv")
        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            showExportSuccess = true
            shareFile(url: fileURL)
        } catch { print("Error exporting: \(error)") }
    }
    
    private func generateCSV(from transactions: [Transaction]) -> String {
        var csv = "Дата,Тип,Категория,Описание,Сумма\n"
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        for t in transactions {
            csv += "\(formatter.string(from: t.transactionDate)),\(t.transactionType.displayName),Категория,\"\(t.description)\",\(t.amount)\n"
        }
        return csv
    }
    
    private func shareFile(url: URL) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let vc = scene.windows.first?.rootViewController else { return }
        let avc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let pop = avc.popoverPresentationController {
            pop.sourceView = vc.view
            pop.sourceRect = CGRect(x: vc.view.bounds.midX, y: vc.view.bounds.midY, width: 0, height: 0)
            pop.permittedArrowDirections = []
        }
        vc.present(avc, animated: true)
    }
    
    private func clearCache() { print("Кэш очищен") }
    private func openPrivacyPolicy() { if let url = URL(string: "https://example.com/privacy") { UIApplication.shared.open(url) } }
    private func contactSupport() { if let url = URL(string: "mailto:support@example.com") { UIApplication.shared.open(url) } }
    private func rateApp() { print("Rate app") }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let color: Color
    let title: String
    var subtitle: String? = nil
    var showChevron: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(0.12))
                        .frame(width: 28, height: 28)
                    Image(systemName: icon)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline).foregroundColor(.primary)
                    if let subtitle {
                        Text(subtitle).font(.caption).foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if showChevron {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary).font(.caption)
                }
            }
        }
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
                    TextField("Полное имя", text: $fullName).disabled(isSaving)
                    TextField("URL аватара", text: $avatarUrl)
                        .keyboardType(.URL).autocapitalization(.none).disableAutocorrection(true).disabled(isSaving)
                        .placeholder(when: avatarUrl.isEmpty) {
                            Text("https://example.com/avatar.jpg").foregroundColor(.secondary)
                        }
                }
                Section {
                    Text("Аватар будет загружен из указанного URL.")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            .navigationTitle("Редактировать профиль")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Отмена") { dismiss() }.disabled(isSaving) }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") { saveProfile() }
                        .disabled(isSaving || fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .overlay { if isSaving { VStack { ProgressView(); Text("Сохранение...") }.padding().background(.thinMaterial).cornerRadius(12) } }
            .alert("Ошибка", isPresented: $showAlert) { Button("OK") { } } message: { Text(alertMessage) }
        }
    }
    
    private func saveProfile() {
        let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let avatar = avatarUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { alertMessage = "Имя не может быть пустым"; showAlert = true; return }
        isSaving = true
        Task {
            defer { isSaving = false }
            do { try await supabaseManager.updateUserProfile(fullName: name, avatarUrl: avatar.isEmpty ? nil : avatar); dismiss() }
            catch { alertMessage = "Ошибка: \(error.localizedDescription)"; showAlert = true }
        }
    }
}

// MARK: - Placeholder Extension
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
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
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle().fill(AppTheme.income.opacity(0.15)).frame(width: 80, height: 80)
                            Image(systemName: "person.badge.plus").font(.system(size: 36)).foregroundStyle(AppTheme.primaryGradient)
                        }
                        Text("Создать аккаунт").font(.title.weight(.bold))
                        Text("Зарегистрируйтесь для сохранения ваших данных")
                            .font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 14) {
                        TextField("Полное имя", text: $fullName)
                            .textFieldStyle(RoundedBorderTextFieldStyle()).autocapitalization(.words).disabled(isLoading)
                        TextField("Email", text: $email)
                            .textFieldStyle(RoundedBorderTextFieldStyle()).keyboardType(.emailAddress).autocapitalization(.none).disableAutocorrection(true).disabled(isLoading)
                        SecureField("Пароль", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle()).disabled(isLoading)
                        SecureField("Подтвердите пароль", text: $confirmPassword)
                            .textFieldStyle(RoundedBorderTextFieldStyle()).disabled(isLoading)
                        
                        if !password.isEmpty { PasswordStrengthView(password: password) }
                        
                        AccentButton("Создать аккаунт", icon: "person.badge.plus") { handleRegister() }
                            .disabled(!isFormValid || isLoading)
                            .opacity(isFormValid ? 1 : 0.5)
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer(minLength: 40)
                    
                    VStack(spacing: 8) {
                        Text("Уже есть аккаунт?").font(.subheadline).foregroundColor(.secondary)
                        Button("Войти в аккаунт") { showLoginView = true }
                            .font(.subheadline.weight(.medium)).foregroundColor(AppTheme.teal)
                    }
                    
                    VStack(spacing: 4) {
                        Text("Создавая аккаунт, вы соглашаетесь с").font(.caption).foregroundColor(.secondary)
                        HStack(spacing: 4) {
                            Button("Условиями использования") { }.font(.caption).foregroundColor(AppTheme.teal)
                            Text("и").font(.caption).foregroundColor(.secondary)
                            Button("Политикой конфиденциальности") { }.font(.caption).foregroundColor(AppTheme.teal)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Регистрация")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Отмена") { dismiss() } }
            }
            .alert("Ошибка", isPresented: $showAlert) { Button("OK") { } } message: { Text(alertMessage) }
            .alert("Успешно!", isPresented: $showSuccess) { Button("OK") { dismiss() } } message: { Text("Аккаунт создан!") }
            .sheet(isPresented: $showLoginView) { SettingsLoginView() }
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty && !fullName.isEmpty && password == confirmPassword && password.count >= 6 && email.contains("@")
    }
    
    private func handleRegister() {
        isLoading = true
        Task {
            do { try await supabaseManager.signUp(email: email, password: password, fullName: fullName); showSuccess = true }
            catch { alertMessage = error.localizedDescription; showAlert = true }
            isLoading = false
        }
    }
}

// MARK: - Password Strength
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
        default: return .strong
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Сила пароля:").font(.caption).foregroundColor(.secondary)
                Spacer()
                Text(strength.displayName).font(.caption.weight(.medium)).foregroundColor(strength.color)
            }
            HStack(spacing: 3) {
                ForEach(0..<5) { i in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(i < strength.score ? strength.color : Color.gray.opacity(0.25))
                        .frame(height: 5)
                }
            }
        }
    }
}

enum PasswordStrength {
    case weak, medium, strong
    var score: Int { switch self { case .weak: return 1; case .medium: return 3; case .strong: return 5 } }
    var color: Color { switch self { case .weak: return AppTheme.expense; case .medium: return AppTheme.warm; case .strong: return AppTheme.income } }
    var displayName: String { switch self { case .weak: return "Слабый"; case .medium: return "Средний"; case .strong: return "Сильный" } }
}

// MARK: - DateFormatter Extensions
extension DateFormatter {
    static let csvFormatter: DateFormatter = { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd HH:mm:ss"; return f }()
    static let fileNameFormatter: DateFormatter = { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd_HH-mm-ss"; return f }()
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
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle().fill(AppTheme.accent.opacity(0.15)).frame(width: 80, height: 80)
                            Image(systemName: "person.circle").font(.system(size: 36)).foregroundStyle(AppTheme.accentGradient)
                        }
                        Text("Войти в аккаунт").font(.title.weight(.bold))
                        Text("Введите данные для входа").font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 14) {
                        TextField("Email", text: $email)
                            .textFieldStyle(RoundedBorderTextFieldStyle()).keyboardType(.emailAddress).autocapitalization(.none).disableAutocorrection(true).disabled(isLoading)
                        SecureField("Пароль", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle()).disabled(isLoading)
                        
                        HStack {
                            Spacer()
                            Button("Забыли пароль?") {
                                alertMessage = "Функция восстановления пароля будет доступна в следующем обновлении"
                                showAlert = true
                            }
                            .font(.caption).foregroundColor(AppTheme.teal)
                        }
                        
                        AccentButton("Войти", icon: "arrow.right.circle.fill", gradient: AppTheme.accentGradient) { handleLogin() }
                            .disabled(!isFormValid || isLoading)
                            .opacity(isFormValid ? 1 : 0.5)
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer(minLength: 60)
                    
                    VStack(spacing: 8) {
                        Text("Нет аккаунта?").font(.subheadline).foregroundColor(.secondary)
                        Button("Создать аккаунт") { showRegisterView = true }
                            .font(.subheadline.weight(.medium)).foregroundColor(AppTheme.teal).disabled(isLoading)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Вход")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Отмена") { dismiss() }.disabled(isLoading) }
            }
            .alert("Ошибка", isPresented: $showAlert) { Button("OK") { } } message: { Text(alertMessage) }
            .alert("Успешно!", isPresented: $showSuccess) { Button("OK") { dismiss() } } message: { Text("Вы успешно вошли в аккаунт") }
            .sheet(isPresented: $showRegisterView) { RegisterView() }
        }
    }
    
    private var isFormValid: Bool { !email.isEmpty && !password.isEmpty && email.contains("@") }
    
    private func handleLogin() {
        guard isFormValid else { return }
        isLoading = true
        Task {
            do {
                try await supabaseManager.signIn(email: email, password: password)
                await MainActor.run { isLoading = false; showSuccess = true }
            } catch {
                await MainActor.run { isLoading = false; alertMessage = "Ошибка входа: \(error.localizedDescription)"; showAlert = true }
            }
        }
    }
}

#Preview {
    SettingsView()
}
