import Foundation
import SwiftUI
import Combine

// MARK: - Supported Currencies

struct AppCurrency: Identifiable, Hashable, Codable {
    let code: String
    let symbol: String
    let name: String
    let flag: String
    
    var id: String { code }
    
    var displayName: String { "\(flag) \(code) — \(name)" }
    var shortDisplay: String { "\(flag) \(code)" }
}

extension AppCurrency {
    static let all: [AppCurrency] = [
        AppCurrency(code: "USD", symbol: "$", name: "US Dollar", flag: "🇺🇸"),
        AppCurrency(code: "EUR", symbol: "€", name: "Euro", flag: "🇪🇺"),
        AppCurrency(code: "GBP", symbol: "£", name: "British Pound", flag: "🇬🇧"),
        AppCurrency(code: "RUB", symbol: "₽", name: "Российский рубль", flag: "🇷🇺"),
        AppCurrency(code: "UZS", symbol: "сўм", name: "Ўзбек сўм", flag: "🇺🇿"),
        AppCurrency(code: "KZT", symbol: "₸", name: "Казахский тенге", flag: "🇰🇿"),
        AppCurrency(code: "TRY", symbol: "₺", name: "Turkish Lira", flag: "🇹🇷"),
        AppCurrency(code: "CNY", symbol: "¥", name: "Chinese Yuan", flag: "🇨🇳"),
        AppCurrency(code: "JPY", symbol: "¥", name: "Japanese Yen", flag: "🇯🇵"),
        AppCurrency(code: "KRW", symbol: "₩", name: "Korean Won", flag: "🇰🇷"),
        AppCurrency(code: "INR", symbol: "₹", name: "Indian Rupee", flag: "🇮🇳"),
        AppCurrency(code: "AED", symbol: "د.إ", name: "UAE Dirham", flag: "🇦🇪"),
        AppCurrency(code: "CHF", symbol: "Fr", name: "Swiss Franc", flag: "🇨🇭"),
        AppCurrency(code: "CAD", symbol: "C$", name: "Canadian Dollar", flag: "🇨🇦"),
        AppCurrency(code: "AUD", symbol: "A$", name: "Australian Dollar", flag: "🇦🇺"),
        AppCurrency(code: "PLN", symbol: "zł", name: "Polish Zloty", flag: "🇵🇱"),
        AppCurrency(code: "GEL", symbol: "₾", name: "Georgian Lari", flag: "🇬🇪"),
        AppCurrency(code: "UAH", symbol: "₴", name: "Украинская гривна", flag: "🇺🇦"),
        AppCurrency(code: "BRL", symbol: "R$", name: "Brazilian Real", flag: "🇧🇷"),
        AppCurrency(code: "THB", symbol: "฿", name: "Thai Baht", flag: "🇹🇭"),
    ]
    
    static let usd = all.first(where: { $0.code == "USD" })!
    
    static func find(_ code: String) -> AppCurrency {
        all.first(where: { $0.code == code }) ?? usd
    }
}

// MARK: - Currency Manager

@MainActor
class CurrencyManager: ObservableObject {
    static let shared = CurrencyManager()
    
    @Published var primaryCurrency: AppCurrency {
        didSet { savePrimaryCurrency() }
    }
    @Published var rates: [String: Double] = [:]
    @Published var isLoadingRates = false
    @Published var hasSelectedCurrency: Bool
    
    private let defaults = UserDefaults.standard
    private let currencyKey = "primaryCurrencyCode"
    private let hasSelectedKey = "hasSelectedCurrency"
    private let ratesKey = "cachedRates"
    private let ratesDateKey = "cachedRatesDate"
    
    private init() {
        let selected = defaults.bool(forKey: hasSelectedKey)
        hasSelectedCurrency = selected
        
        if let code = defaults.string(forKey: currencyKey) {
            primaryCurrency = AppCurrency.find(code)
        } else {
            primaryCurrency = .usd
        }
        
        loadCachedRates()
        
        Task { await fetchRates() }
    }
    
    func selectPrimaryCurrency(_ currency: AppCurrency) {
        primaryCurrency = currency
        hasSelectedCurrency = true
        defaults.set(true, forKey: hasSelectedKey)
    }
    
    // MARK: - Conversion
    
    func convert(_ amount: Double, from: String, to: String) -> Double {
        if from == to { return amount }
        
        guard let fromRate = rate(for: from),
              let toRate = rate(for: to) else {
            return amount
        }
        
        let amountInUSD = amount / fromRate
        return amountInUSD * toRate
    }
    
    func convertToPrimary(_ amount: Double, from: String) -> Double {
        convert(amount, from: from, to: primaryCurrency.code)
    }
    
    private func rate(for code: String) -> Double? {
        if code == "USD" { return 1.0 }
        return rates[code]
    }
    
    // MARK: - Formatting
    
    func format(_ amount: Double, currencyCode: String? = nil) -> String {
        let code = currencyCode ?? primaryCurrency.code
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = needsDecimals(code) ? 2 : 0
        formatter.groupingSeparator = " "
        formatter.usesGroupingSeparator = true
        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
    
    func formatInput(_ text: String) -> String {
        let cleaned = text.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")
        
        guard let number = Double(cleaned) else { return text }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        
        if cleaned.hasSuffix(".") || cleaned.hasSuffix(".0") || cleaned.hasSuffix(".00") {
            let intPart = Int(number)
            let formatted = NumberFormatter.localizedString(from: NSNumber(value: intPart), number: .none)
            let parts = cleaned.split(separator: ".", maxSplits: 1)
            let decimalPart = parts.count > 1 ? String(parts[1]) : ""
            
            let nf = NumberFormatter()
            nf.numberStyle = .decimal
            nf.groupingSeparator = " "
            nf.usesGroupingSeparator = true
            nf.maximumFractionDigits = 0
            let intFormatted = nf.string(from: NSNumber(value: intPart)) ?? "\(intPart)"
            return decimalPart.isEmpty ? "\(intFormatted)." : "\(intFormatted).\(decimalPart)"
        }
        
        return formatter.string(from: NSNumber(value: number)) ?? text
    }
    
    func parseAmount(_ text: String) -> Double? {
        let cleaned = text.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }
    
    private func needsDecimals(_ code: String) -> Bool {
        let noDecimals = ["UZS", "KRW", "JPY", "KZT", "VND", "CLP"]
        return !noDecimals.contains(code)
    }
    
    // MARK: - Network
    
    func fetchRates() async {
        isLoadingRates = true
        defer { isLoadingRates = false }
        
        if let cached = loadCachedRatesIfFresh() {
            rates = cached
            return
        }
        
        do {
            let url = URL(string: "https://open.er-api.com/v6/latest/USD")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(ExchangeRateResponse.self, from: data)
            
            if response.result == "success" {
                rates = response.rates
                cacheRates(response.rates)
            }
        } catch {
            print("Exchange rate fetch failed: \(error). Using cached/fallback rates.")
            if rates.isEmpty {
                rates = Self.fallbackRates
            }
        }
    }
    
    // MARK: - Cache
    
    private func cacheRates(_ rates: [String: Double]) {
        if let data = try? JSONEncoder().encode(rates) {
            defaults.set(data, forKey: ratesKey)
            defaults.set(Date(), forKey: ratesDateKey)
        }
    }
    
    private func loadCachedRates() {
        if let data = defaults.data(forKey: ratesKey),
           let cached = try? JSONDecoder().decode([String: Double].self, from: data) {
            rates = cached
        } else {
            rates = Self.fallbackRates
        }
    }
    
    private func loadCachedRatesIfFresh() -> [String: Double]? {
        guard let date = defaults.object(forKey: ratesDateKey) as? Date,
              Date().timeIntervalSince(date) < 3600,
              let data = defaults.data(forKey: ratesKey),
              let cached = try? JSONDecoder().decode([String: Double].self, from: data)
        else { return nil }
        return cached
    }
    
    private func savePrimaryCurrency() {
        defaults.set(primaryCurrency.code, forKey: currencyKey)
    }
    
    static let fallbackRates: [String: Double] = [
        "USD": 1.0, "EUR": 0.92, "GBP": 0.79, "RUB": 96.5,
        "UZS": 12750, "KZT": 470, "TRY": 38.5, "CNY": 7.25,
        "JPY": 154, "KRW": 1380, "INR": 83.5, "AED": 3.67,
        "CHF": 0.88, "CAD": 1.37, "AUD": 1.54, "PLN": 3.95,
        "GEL": 2.75, "UAH": 41.2, "BRL": 5.05, "THB": 35.8
    ]
}

// MARK: - API Response

struct ExchangeRateResponse: Codable {
    let result: String
    let rates: [String: Double]
}
