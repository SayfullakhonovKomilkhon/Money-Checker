//
//  UserBalance.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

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

// MARK: - Helper Extensions
extension UserBalance {
    var formattedAmount: String {
        balance.formatted(.currency(code: currency))
    }
    
    static let placeholder = UserBalance(
        id: UUID(),
        userId: UUID(),
        balance: 0.0,
        currency: "USD",
        updatedAt: Date()
    )
} 