import Foundation

struct UserBalance: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var balance: Double
    let currency: String
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case balance
        case currency
        case updatedAt = "updated_at"
    }
}

extension UserBalance {
    var formattedAmount: String {
        MoneyFormatter.shared.format(balance)
    }
    
    static let placeholder = UserBalance(
        id: UUID(),
        userId: UUID(),
        balance: 0.0,
        currency: "USD",
        updatedAt: Date()
    )
}
