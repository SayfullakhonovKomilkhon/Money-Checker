//
//  PlannedExpense.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

struct PlannedExpense: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var title: String
    var amount: Double
    let date: String
    var notificationEnabled: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case amount
        case date
        case notificationEnabled = "notification_enabled"
    }
}

extension PlannedExpense {
    var formattedAmount: String {
        amount.formatted(.currency(code: "RUB"))
    }
    
    var formattedDate: String {
        return date
    }
    
    var isUpcoming: Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let expenseDate = dateFormatter.date(from: date) else { return false }
        return expenseDate > Date()
    }
    
    var daysUntil: Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let expenseDate = dateFormatter.date(from: date) else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: expenseDate).day ?? 0
    }
} 