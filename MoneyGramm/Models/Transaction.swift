//
//  Transaction.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation
import SwiftUI

enum TransactionType: String, Codable, CaseIterable {
    case income = "income"
    case expense = "expense"
    
    var displayName: String {
        switch self {
        case .income: return "Доход"
        case .expense: return "Расход"
        }
    }
    
    var systemImage: String {
        switch self {
        case .income: return "plus.circle.fill"
        case .expense: return "minus.circle.fill"
        }
    }
}

enum InputMethod: String, Codable, CaseIterable {
    case manual = "manual"
    case automatic = "automatic"
    case fromImport = "import"
    
    var displayName: String {
        switch self {
        case .manual: return "Ручной ввод"
        case .automatic: return "Автоматический"
        case .fromImport: return "Импорт"
        }
    }
}

struct Transaction: Codable, Identifiable {
    let id: UUID
    var userId: UUID
    var categoryId: UUID?
    var amount: Double
    var description: String
    let transactionDate: Date
    let transactionType: TransactionType
    let inputMethod: InputMethod
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case categoryId = "category_id"
        case amount
        case description
        case transactionDate = "transaction_date"
        case transactionType = "transaction_type"
        case inputMethod = "input_method"
        case createdAt = "created_at"
    }
}

// MARK: - Helper Extensions
extension Transaction {
    var formattedAmount: String {
        amount.formatted(.currency(code: "USD"))
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: transactionDate)
    }
    
    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd"
        return formatter.string(from: transactionDate)
    }
    
    static let placeholder = Transaction(
        id: UUID(),
        userId: UUID(),
        categoryId: UUID(),
        amount: 1000.0,
        description: "Example transaction",
        transactionDate: Date(),
        transactionType: .expense,
        inputMethod: .manual,
        createdAt: Date()
    )
}

struct TransactionWithCategory: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var amount: Double
    var description: String
    let transactionDate: Date
    let transactionType: TransactionType
    let category: Category

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case amount
        case description
        case transactionDate = "transaction_date"
        case transactionType = "transaction_type"
        case category = "categories"
    }
}

extension TransactionWithCategory {
    var formattedAmount: String {
        amount.formatted(.currency(code: "USD"))
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: transactionDate)
    }
    
    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd"
        return formatter.string(from: transactionDate)
    }
} 