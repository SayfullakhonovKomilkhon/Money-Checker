//
//  LoginView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var alertMessage = ""
    @State private var showAlert = false

    var body: some View {
        VStack(spacing: 20) {
            // Логотип или заголовок
            VStack(spacing: 8) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("MoneyGramm")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Управление личными финансами")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)
            
            Spacer()
            
            // Форма входа
            VStack(spacing: 16) {
                Text("Вход в аккаунт")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                
                SecureField("Пароль", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button(action: {
                    handleSignIn()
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
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(isLoading || email.isEmpty || password.isEmpty)
                
                // Демо-режим для тестирования
                Button(action: {
                    enterDemoMode()
                }) {
                    Text("Попробовать демо")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            // Информация о регистрации
            VStack(spacing: 8) {
                Text("Нет аккаунта?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("Зарегистрируйтесь в настройках после входа")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.bottom, 20)
        }
        .alert("Ошибка", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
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
        // Создаем демо-пользователя для тестирования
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