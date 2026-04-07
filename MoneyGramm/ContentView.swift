import SwiftUI

struct ContentView: View {
    @StateObject private var supabaseManager = SupabaseManager.shared
    @StateObject private var currencyManager = CurrencyManager.shared
    
    var body: some View {
        if supabaseManager.isAuthenticated || supabaseManager.isDemoMode {
            if !currencyManager.hasSelectedCurrency {
                CurrencyPickerView()
            } else {
                MainTabView()
            }
        } else {
            LoginView()
        }
    }
}

#Preview {
    ContentView()
}
