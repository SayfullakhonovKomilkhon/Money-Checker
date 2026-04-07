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
    var paidAmount: Double
    let date: String
    var notificationEnabled: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case amount
        case paidAmount = "paid_amount"
        case date
        case notificationEnabled = "notification_enabled"
    }
    
    init(id: UUID, userId: UUID, title: String, amount: Double, paidAmount: Double = 0, date: String, notificationEnabled: Bool) {
        self.id = id
        self.userId = userId
        self.title = title
        self.amount = amount
        self.paidAmount = paidAmount
        self.date = date
        self.notificationEnabled = notificationEnabled
    }
}

extension PlannedExpense {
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