//
//  Goal.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

struct Goal: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    private let _dueDate: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case targetAmount = "target_amount"
        case currentAmount = "current_amount"
        case _dueDate = "due_date"
    }
    
    // Инициализатор для создания новых целей
    init(id: UUID, userId: UUID, title: String, targetAmount: Double, currentAmount: Double, dueDate: String) {
        self.id = id
        self.userId = userId
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self._dueDate = dueDate
    }
}

extension Goal: GoalProtocol {
    var dueDate: Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.date(from: _dueDate) ?? Date()
    }
    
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
    
    var formattedDueDate: String {
        return _dueDate
    }
    
    var daysRemaining: Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = dateFormatter.date(from: _dueDate) else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
    }
    
    var formattedRemainingAmount: String {
        (targetAmount - currentAmount).formatted(.currency(code: "USD"))
    }
} 
