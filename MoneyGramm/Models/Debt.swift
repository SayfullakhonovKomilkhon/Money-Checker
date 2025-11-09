//
//  Debt.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

struct Debt: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String
    let amount: Double
    let dueDate: String
    let status: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case amount
        case dueDate = "due_date"
        case status
    }
}

extension Debt {
    var formattedAmount: String {
        amount.formatted(.currency(code: "RUB"))
    }
    
    var formattedDueDate: String {
        return dueDate
    }
    
    var debtStatusDisplayName: String {
        switch status.lowercased() {
        case "pending":
            return "В ожидании"
        case "paid":
            return "Оплачено"
        case "overdue":
            return "Просрочено"
        case "partial":
            return "Частично оплачено"
        default:
            return status.capitalized
        }
    }
    
    var isOverdue: Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = dateFormatter.date(from: dueDate) else { return false }
        return date < Date() && status.lowercased() != "paid"
    }
    
    var daysUntilDue: Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = dateFormatter.date(from: dueDate) else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
    }
} 