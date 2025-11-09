//
//  SavingsGoal.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

struct SavingsGoal: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    var monthlyContribution: Double
    let deadline: Date
    let category: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case targetAmount = "target_amount"
        case currentAmount = "current_amount"
        case monthlyContribution = "monthly_contribution"
        case deadline
        case category
        case createdAt = "created_at"
    }
}

extension SavingsGoal: GoalProtocol {
    var formattedCurrentAmount: String {
        currentAmount.formatted(.currency(code: "USD"))
    }
    
    var formattedTargetAmount: String {
        targetAmount.formatted(.currency(code: "USD"))
    }
    
    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return currentAmount / targetAmount
    }
    
    var progressPercentage: Int {
        Int(progress * 100)
    }
    
    var isCompleted: Bool {
        currentAmount >= targetAmount
    }
    
    var dueDate: Date {
        return deadline
    }
    
    var formattedDueDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter.string(from: deadline)
    }
    
    var daysRemaining: Int {
        return Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
    }
    
    var formattedRemainingAmount: String {
        (targetAmount - currentAmount).formatted(.currency(code: "USD"))
    }
} 