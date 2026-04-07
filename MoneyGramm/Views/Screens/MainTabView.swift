import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                
                HistoryView()
                    .tag(1)
                
                GoalsView()
                    .tag(2)
                
                AnalyticsView()
                    .tag(3)
                
                SettingsView()
                    .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: selectedTab)
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 80)
            }
            
            customTabBar
            
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    FloatingButton(
                        icon: "gearshape.fill",
                        title: "Настройки",
                        isSelected: selectedTab == 4
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = 4
                        }
                    }
                    .padding(.trailing, 16)
                }
                .padding(.bottom, 95)
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
    
    private var customTabBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.gray.opacity(0.15))
                .frame(height: 0.5)
            
            HStack(spacing: 0) {
                TabBarItem(
                    icon: "house.fill",
                    title: "Дом",
                    isSelected: selectedTab == 0
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 0
                    }
                }
                
                TabBarItem(
                    icon: "clock.fill",
                    title: "История",
                    isSelected: selectedTab == 1
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 1
                    }
                }
                
                AddTransactionButton()
                
                TabBarItem(
                    icon: "target",
                    title: "Цели",
                    isSelected: selectedTab == 2
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 2
                    }
                }
                
                TabBarItem(
                    icon: "chart.bar.fill",
                    title: "Аналитика",
                    isSelected: selectedTab == 3
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 3
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 2)
        }
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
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
                    if isSelected {
                        Capsule()
                            .fill(AppTheme.income.opacity(0.15))
                            .frame(width: 56, height: 30)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    Image(systemName: icon)
                        .font(.system(size: isSelected ? 19 : 17, weight: isSelected ? .semibold : .medium))
                        .foregroundColor(isSelected ? AppTheme.income : .secondary)
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? AppTheme.income : .secondary)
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
                    Circle()
                        .fill(AppTheme.primaryGradient)
                        .frame(width: 52, height: 52)
                        .shadow(color: AppTheme.income.opacity(0.35), radius: 10, x: 0, y: 4)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
                .offset(y: -10)
                
                Text("Добавить")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(AppTheme.income)
                    .lineLimit(1)
                    .offset(y: -10)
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
            VStack(spacing: 5) {
                ZStack {
                    Circle()
                        .fill(isSelected ? AppTheme.primaryGradient : LinearGradient(colors: [Color(.systemGray5)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 42, height: 42)
                        .shadow(color: isSelected ? AppTheme.income.opacity(0.3) : .black.opacity(0.08), radius: 6, x: 0, y: 3)
                    
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(isSelected ? .white : .secondary)
                }
                
                Text(title)
                    .font(.system(size: 9, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? AppTheme.income : .secondary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct AddButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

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
