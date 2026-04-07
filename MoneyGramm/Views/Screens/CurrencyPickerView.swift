import SwiftUI

struct CurrencyPickerView: View {
    @StateObject private var currencyManager = CurrencyManager.shared
    @State private var searchText = ""
    @State private var selected: AppCurrency?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0D1B2A"), Color(hex: "1B2838")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                headerSection
                searchBar
                currencyList
                confirmButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 72, height: 72)
                    .shadow(color: AppTheme.income.opacity(0.3), radius: 16)
                
                Image(systemName: "coloncurrencysign.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.white)
            }
            
            Text("Выберите валюту")
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
            
            Text("Все суммы будут отображаться в выбранной валюте. Вы сможете изменить её позже в настройках.")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
    }
    
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.4))
            
            TextField("Поиск валюты...", text: $searchText)
                .foregroundColor(.white)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.1), lineWidth: 1))
        )
    }
    
    private var currencyList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 8) {
                ForEach(filteredCurrencies) { currency in
                    currencyRow(currency)
                }
            }
        }
    }
    
    private func currencyRow(_ currency: AppCurrency) -> some View {
        let isSelected = selected?.code == currency.code
        
        return Button {
            withAnimation(.spring(response: 0.25)) {
                selected = currency
            }
        } label: {
            HStack(spacing: 14) {
                Text(currency.flag)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(currency.code)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white)
                    Text(currency.name)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Text(currency.symbol)
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.4))
                
                ZStack {
                    Circle()
                        .stroke(isSelected ? AppTheme.income : .white.opacity(0.2), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if isSelected {
                        Circle()
                            .fill(AppTheme.income)
                            .frame(width: 16, height: 16)
                    }
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? AppTheme.income.opacity(0.1) : .white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? AppTheme.income.opacity(0.4) : .clear, lineWidth: 1)
                    )
            )
        }
    }
    
    private var confirmButton: some View {
        Button {
            if let currency = selected {
                currencyManager.selectPrimaryCurrency(currency)
            }
        } label: {
            Text("Продолжить")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(selected != nil ? AppTheme.primaryGradient : LinearGradient(colors: [.gray.opacity(0.4)], startPoint: .leading, endPoint: .trailing))
                )
        }
        .disabled(selected == nil)
    }
    
    private var filteredCurrencies: [AppCurrency] {
        if searchText.isEmpty { return AppCurrency.all }
        let query = searchText.lowercased()
        return AppCurrency.all.filter {
            $0.code.lowercased().contains(query) ||
            $0.name.lowercased().contains(query)
        }
    }
}

// MARK: - Settings Currency Row

struct CurrencySettingsView: View {
    @StateObject private var currencyManager = CurrencyManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var selected: AppCurrency?
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField("Поиск...", text: $searchText)
                    }
                }
                
                Section("Текущая валюта") {
                    HStack {
                        Text(currencyManager.primaryCurrency.flag)
                            .font(.title2)
                        VStack(alignment: .leading) {
                            Text(currencyManager.primaryCurrency.code).font(.headline)
                            Text(currencyManager.primaryCurrency.name).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.income)
                    }
                }
                
                Section("Все валюты") {
                    ForEach(filteredCurrencies) { currency in
                        Button {
                            currencyManager.selectPrimaryCurrency(currency)
                            dismiss()
                        } label: {
                            HStack {
                                Text(currency.flag).font(.title2)
                                VStack(alignment: .leading) {
                                    Text(currency.code).font(.headline).foregroundColor(.primary)
                                    Text(currency.name).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(currency.symbol).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Валюта")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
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
