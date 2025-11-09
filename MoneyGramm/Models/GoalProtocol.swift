//
//  GoalProtocol.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

protocol GoalProtocol: Identifiable {
    var id: UUID { get }
    var title: String { get }
    var formattedCurrentAmount: String { get }
    var formattedTargetAmount: String { get }
    var progress: Double { get }
    var progressPercentage: Int { get }
    var isCompleted: Bool { get }
    var dueDate: Date { get }
    var formattedDueDate: String { get }
    var daysRemaining: Int { get }
    var formattedRemainingAmount: String { get }
} 