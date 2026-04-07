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
    var paidAmount: Double
    let dueDate: String
    var status: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case amount
        case paidAmount = "paid_amount"
        case dueDate = "due_date"
        case status
    }
    
    init(id: UUID, userId: UUID, title: String, amount: Double, paidAmount: Double = 0, dueDate: String, status: String) {
        self.id = id
        self.userId = userId
        self.title = title
        self.amount = amount
        self.paidAmount = paidAmount
        self.dueDate = dueDate
        self.status = status
    }
}

extension Debt {
    var formattedAmount: String {
        MoneyFormatter.shared.format(amount)
    }
    
    var formattedPaidAmount: String {
        MoneyFormatter.shared.format(paidAmount)
    }
    
    var remainingAmount: Double {
        max(amount - paidAmount, 0)
    }
    
    var formattedRemainingAmount: String {
        MoneyFormatter.shared.format(remainingAmount)
    }
    
    var progress: Double {
        guard amount > 0 else { return 0 }
        return min(paidAmount / amount, 1.0)
    }
    
    var progressPercentage: Int {
        Int(progress * 100)
    }
    
    var isPaid: Bool {
        paidAmount >= amount
    }
    
    var formattedDueDate: String {
        return dueDate
    }
    
    var debtStatusDisplayName: String {
        if isPaid { return "Оплачено" }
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
        return date < Date() && status.lowercased() != "paid" && !isPaid
    }
    
    var daysUntilDue: Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = dateFormatter.date(from: dueDate) else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
    }
    
    var autoStatus: String {
        if isPaid { return "paid" }
        if paidAmount > 0 { return "partial" }
        if isOverdue { return "overdue" }
        return "pending"
    }
} 