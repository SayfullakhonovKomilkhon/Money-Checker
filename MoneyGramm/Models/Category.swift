//
//  Category.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation
import SwiftUI

struct Category: Codable, Identifiable, Hashable {
    let id: UUID
    let userId: UUID?
    var name: String
    var icon: String
    var color: String
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case icon
        case color
        case createdAt = "created_at"
    }
    
    var colorValue: Color {
        Color(hex: color)
    }
    
    // Decoder init to handle potential null values from DB
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        userId = try container.decodeIfPresent(UUID.self, forKey: .userId)
        name = try container.decode(String.self, forKey: .name)
        
        // Handle icon field - use default if null/empty
        if let iconValue = try container.decodeIfPresent(String.self, forKey: .icon), !iconValue.isEmpty {
            icon = iconValue
        } else {
            icon = "questionmark.circle"  // Default icon
        }
        
        // Handle color field - use default if null/empty
        if let colorValue = try container.decodeIfPresent(String.self, forKey: .color), !colorValue.isEmpty {
            color = colorValue
        } else {
            color = "#808080" // Default gray color if null
        }
        
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
    }
    
    // Added a non-Codable initializer to be used internally
    init(id: UUID, userId: UUID?, name: String, icon: String, color: String, createdAt: Date?) {
        self.id = id
        self.userId = userId
        self.name = name
        self.icon = icon
        self.color = color
        self.createdAt = createdAt
    }
}

// MARK: - Default Categories
extension Category {
    static let defaultIncomeCategories: [Category] = [
        Category(id: UUID(), userId: nil, name: "Зарплата", icon: "briefcase.fill", color: "#4CAF50", createdAt: Date()),
        Category(id: UUID(), userId: nil, name: "Подарки", icon: "gift.fill", color: "#2196F3", createdAt: Date()),
        Category(id: UUID(), userId: nil, name: "Инвестиции", icon: "chart.bar.xaxis", color: "#FFC107", createdAt: Date())
    ]
    
    static let defaultExpenseCategories: [Category] = [
        Category(id: UUID(), userId: nil, name: "Продукты", icon: "cart.fill", color: "#F44336", createdAt: Date()),
        Category(id: UUID(), userId: nil, name: "Транспорт", icon: "car.fill", color: "#9C27B0", createdAt: Date()),
        Category(id: UUID(), userId: nil, name: "Развлечения", icon: "film.fill", color: "#673AB7", createdAt: Date()),
        Category(id: UUID(), userId: nil, name: "Счета", icon: "scroll.fill", color: "#009688", createdAt: Date()),
        Category(id: UUID(), userId: nil, name: "Здоровье", icon: "heart.fill", color: "#E91E63", createdAt: Date())
    ]
} 