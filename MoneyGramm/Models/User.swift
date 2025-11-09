//
//  User.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: UUID
    var fullName: String?
    var avatarUrl: String?
    let createdAt: Date?
    let updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // Инициализатор для создания пользователя
    init(id: UUID, fullName: String?, avatarUrl: String?, createdAt: Date?, updatedAt: Date?) {
        self.id = id
        self.fullName = fullName
        self.avatarUrl = avatarUrl
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // Метод для обновления профиля
    func updating(fullName: String?, avatarUrl: String?) -> User {
        return User(
            id: self.id,
            fullName: fullName ?? self.fullName,
            avatarUrl: avatarUrl ?? self.avatarUrl,
            createdAt: self.createdAt,
            updatedAt: Date()
        )
    }
    
    // Проверка, является ли пользователь демо
    var isDemo: Bool {
        return id.uuidString.hasPrefix("79594d62-5472-4d5a-8743-86788")
    }
    
    // Отображаемое имя пользователя
    var displayName: String {
        return fullName ?? "Пользователь"
    }
    
    // URL аватара для отображения
    var avatarDisplayURL: URL? {
        guard let avatarUrl = avatarUrl, !avatarUrl.isEmpty else { return nil }
        return URL(string: avatarUrl)
    }
}

// MARK: - Default User
extension User {
    static let placeholder = User(
        id: UUID(),
        fullName: "Пользователь",
        avatarUrl: nil,
        createdAt: Date(),
        updatedAt: Date()
    )
    
    static let demo = User(
        id: UUID(uuidString: "79594d62-5472-4d5a-8743-86788f8b8b8b")!,
        fullName: "Demo User",
        avatarUrl: nil,
        createdAt: Date(),
        updatedAt: Date()
    )
} 