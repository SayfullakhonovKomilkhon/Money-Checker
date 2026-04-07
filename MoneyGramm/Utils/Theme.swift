import SwiftUI

// MARK: - App Theme

enum AppTheme {
    // Primary gradient (emerald → teal)
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "00B894"), Color(hex: "00CEC9")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Accent gradient (teal → indigo)
    static let accentGradient = LinearGradient(
        colors: [Color(hex: "6C5CE7"), Color(hex: "A29BFE")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Balance card gradient
    static let balanceGradient = LinearGradient(
        colors: [Color(hex: "0D1B2A"), Color(hex: "1B2838"), Color(hex: "1A3A4A")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Income color
    static let income = Color(hex: "00B894")
    // Expense color
    static let expense = Color(hex: "FF6B6B")
    // Accent
    static let accent = Color(hex: "6C5CE7")
    // Teal accent
    static let teal = Color(hex: "00CEC9")
    // Warm orange
    static let warm = Color(hex: "FDCB6E")
    
    // Card corner radius
    static let cardRadius: CGFloat = 20
    // Small radius
    static let smallRadius: CGFloat = 14
}

// MARK: - Glassmorphic Card

struct GlassCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = 20
    
    init(padding: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.padding = padding
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.3), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
            )
    }
}

// MARK: - Gradient Card

struct GradientCard<Content: View>: View {
    let gradient: LinearGradient
    let content: Content
    
    init(gradient: LinearGradient = AppTheme.balanceGradient, @ViewBuilder content: () -> Content) {
        self.gradient = gradient
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                    .fill(gradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                            .stroke(.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 16, x: 0, y: 8)
            )
    }
}

// MARK: - Accent Button

struct AccentButton: View {
    let title: String
    let icon: String?
    let gradient: LinearGradient
    let action: () -> Void
    
    init(_ title: String, icon: String? = nil, gradient: LinearGradient = AppTheme.primaryGradient, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.gradient = gradient
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.smallRadius)
                    .fill(gradient)
                    .shadow(color: AppTheme.income.opacity(0.3), radius: 8, x: 0, y: 4)
            )
        }
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var trailing: String? = nil
    var trailingAction: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            Text(title)
                .font(.title3.weight(.bold))
            
            Spacer()
            
            if let trailing {
                Button(action: { trailingAction?() }) {
                    Text(trailing)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.teal)
                }
            }
        }
    }
}
