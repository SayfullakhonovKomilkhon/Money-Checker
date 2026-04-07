import SwiftUI

struct LoginView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var alertMessage = ""
    @State private var showAlert = false

    var body: some View {
        ZStack {
            backgroundGradient
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    Spacer().frame(height: 60)
                    
                    logoSection
                    
                    formSection
                    
                    demoButton
                    
                    Spacer().frame(height: 20)
                    
                    footerSection
                }
                .padding(.horizontal, 28)
            }
        }
        .alert("Ошибка", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(hex: "0D1B2A"),
                Color(hex: "1B2838"),
                Color(hex: "0D1B2A")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            Circle()
                .fill(AppTheme.income.opacity(0.08))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: -100, y: -200)
        )
        .overlay(
            Circle()
                .fill(AppTheme.accent.opacity(0.06))
                .frame(width: 250, height: 250)
                .blur(radius: 60)
                .offset(x: 120, y: 300)
        )
        .ignoresSafeArea()
    }
    
    private var logoSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 90, height: 90)
                    .shadow(color: AppTheme.income.opacity(0.4), radius: 20, x: 0, y: 8)
                
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(.white)
            }
            
            Text("MoneyGramm")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text("Управление личными финансами")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    private var formSection: some View {
        VStack(spacing: 20) {
            Text("Вход в аккаунт")
                .font(.title3.weight(.semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    Image(systemName: "envelope.fill")
                        .foregroundColor(.white.opacity(0.5))
                        .frame(width: 20)
                    
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .foregroundColor(.white)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                        .fill(.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                                .stroke(.white.opacity(0.12), lineWidth: 1)
                        )
                )
                
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.white.opacity(0.5))
                        .frame(width: 20)
                    
                    SecureField("Пароль", text: $password)
                        .foregroundColor(.white)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                        .fill(.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                                .stroke(.white.opacity(0.12), lineWidth: 1)
                        )
                )
            }
            
            Button(action: { handleSignIn() }) {
                HStack(spacing: 8) {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.8)
                    }
                    Text("Войти")
                        .fontWeight(.bold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                        .fill(AppTheme.primaryGradient)
                        .shadow(color: AppTheme.income.opacity(0.3), radius: 12, x: 0, y: 6)
                )
            }
            .disabled(isLoading || email.isEmpty || password.isEmpty)
            .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .fill(.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                        .stroke(.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
    
    private var demoButton: some View {
        Button(action: { enterDemoMode() }) {
            HStack(spacing: 8) {
                Image(systemName: "play.circle.fill")
                Text("Попробовать демо")
            }
            .font(.subheadline.weight(.medium))
            .foregroundColor(AppTheme.teal)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                    .stroke(AppTheme.teal.opacity(0.4), lineWidth: 1)
            )
        }
    }
    
    private var footerSection: some View {
        VStack(spacing: 8) {
            Text("Нет аккаунта?")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.5))
            
            Text("Зарегистрируйтесь в настройках после входа")
                .font(.caption)
                .foregroundColor(.white.opacity(0.35))
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 30)
    }

    private func handleSignIn() {
        isLoading = true
        Task {
            do {
                try await supabaseManager.signIn(email: email, password: password)
            } catch {
                alertMessage = error.localizedDescription
                showAlert = true
            }
            isLoading = false
        }
    }
    
    private func enterDemoMode() {
        let demoUser = User(
            id: UUID(),
            fullName: "Демо Пользователь",
            avatarUrl: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
        supabaseManager.currentUser = demoUser
    }
}
