//
//  Saving.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

struct Saving: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String
    let amount: Double
    let type: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case amount
        case type
        case createdAt = "created_at"
    }
}

extension Saving {
    var formattedAmount: String {
        amount.formatted(.currency(code: "RUB"))
    }
    
    var formattedCreatedAt: String {
        return createdAt
    }
    
    var savingTypeDisplayName: String {
        switch type.lowercased() {
        case "emergency":
            return "Экстренный фонд"
        case "vacation":
            return "Отпуск"
        case "purchase":
            return "Покупка"
        case "investment":
            return "Инвестиции"
        default:
            return type.capitalized
        }
    }
} 