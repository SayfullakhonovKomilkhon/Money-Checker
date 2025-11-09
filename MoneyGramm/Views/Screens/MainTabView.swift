//
//  MainTabView.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Основной контент с плавным свайпом
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                
                HistoryView()
                    .tag(1)
                
                // Пустой view для центральной кнопки добавления
                Color.clear
                    .tag(2)
                
                GoalsView()
                    .tag(3)
                
                AnalyticsView()
                    .tag(4)
                
                SettingsView()
                    .tag(5)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: selectedTab)
            .safeAreaInset(edge: .bottom) {
                // Создаём пространство для кастомной таб-бар
                Color.clear.frame(height: 90)
            }
            
            // Современная таб-бар внизу
            VStack(spacing: 0) {
                // Тонкая линия-разделитель
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 0.5)
                
                HStack(spacing: 0) {
                    // Дом
                    TabBarItem(
                        icon: "house.fill",
                        title: "Дом",
                        isSelected: selectedTab == 0
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 0
                        }
                    }
                    
                    // История
                    TabBarItem(
                        icon: "clock.fill",
                        title: "История",
                        isSelected: selectedTab == 1
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 1
                        }
                    }
                    
                    // Центральная кнопка добавления транзакции
                    AddTransactionButton()
                    
                    // Цели
                    TabBarItem(
                        icon: "target",
                        title: "Цели",
                        isSelected: selectedTab == 3
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 3
                        }
                    }
                    
                    // Аналитика
                    TabBarItem(
                        icon: "chart.bar.fill",
                        title: "Аналитика",
                        isSelected: selectedTab == 4
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 4
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(
                    // Размытый фон для современного вида
                    Color(.systemBackground)
                        .background(.ultraThinMaterial)
                )
            }
            .background(.ultraThinMaterial)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            
            // Плавающая кнопка для настроек
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    // Кнопка настроек
                    FloatingButton(
                        icon: "gearshape.fill",
                        title: "Настройки",
                        isSelected: selectedTab == 5
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 5
                        }
                    }
                    .padding(.trailing, 16)
                }
                .padding(.bottom, 100) // Отступ от нижней таб-бар
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct TabBarItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    // Активная подложка
                    if isSelected {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.blue.opacity(0.15))
                            .frame(width: 64, height: 32)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Иконка
                    Image(systemName: icon)
                        .font(.system(size: isSelected ? 20 : 18, weight: isSelected ? .semibold : .medium))
                        .foregroundColor(isSelected ? .blue : .secondary)
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                
                // Текст
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? .blue : .secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct AddTransactionButton: View {
    @State private var showAddTransaction = false
    
    var body: some View {
        Button(action: {
            showAddTransaction = true
        }) {
            VStack(spacing: 4) {
                ZStack {
                    // Круглый фон
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    // Иконка плюса
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                .scaleEffect(1.0)
                
                // Подпись
                Text("Добавить")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.blue)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(AddButtonStyle())
        .sheet(isPresented: $showAddTransaction) {
            AddTransactionView()
        }
    }
}

struct FloatingButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    // Круглый фон
                    Circle()
                        .fill(isSelected ? Color.blue : Color(.systemGray5))
                        .frame(width: 44, height: 44)
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Иконка
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isSelected ? .white : .secondary)
                }
                
                // Подпись
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? .blue : .secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// Специальный стиль для центральной кнопки добавления
struct AddButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// Кастомный стиль кнопки с анимацией нажатия
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    MainTabView()
} 