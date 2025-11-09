//
//  Notification.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

enum NotificationType: String, Codable, CaseIterable {
    case goal = "goal"
    case expense = "expense"
    case reminder = "reminder"
    case limit = "limit"
    
    var displayName: String {
        switch self {
        case .goal: return "Цель"
        case .expense: return "Расход"
        case .reminder: return "Напоминание"
        case .limit: return "Лимит"
        }
    }
}

struct Notification: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let type: NotificationType
    var message: String
    let relatedGoalId: UUID?
    let relatedLimitId: UUID?
    var isRead: Bool
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case type
        case message
        case relatedGoalId = "related_goal_id"
        case relatedLimitId = "related_limit_id"
        case isRead = "is_read"
        case createdAt = "created_at"
    }
}

extension Notification {
    var formattedDate: String {
        guard let createdAt = createdAt else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: createdAt)
    }
    
    var timeAgo: String {
        guard let createdAt = createdAt else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
} 