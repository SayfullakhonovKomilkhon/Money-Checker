//
//  DataRefreshNotifications.swift
//  MoneyGramm
//
//  Created by Mac on 08/07/25.
//

import Foundation

extension NSNotification.Name {
    static let transactionAdded = NSNotification.Name("transactionAdded")
    static let balanceUpdated = NSNotification.Name("balanceUpdated")
    static let goalAdded = NSNotification.Name("goalAdded")
}

class DataRefreshManager {
    static let shared = DataRefreshManager()
    
    private init() {}
    
    func notifyTransactionAdded() {
        NotificationCenter.default.post(name: NSNotification.Name.transactionAdded, object: nil)
    }
    
    func notifyBalanceUpdated() {
        NotificationCenter.default.post(name: NSNotification.Name.balanceUpdated, object: nil)
    }
    
    func notifyGoalAdded() {
        NotificationCenter.default.post(name: NSNotification.Name.goalAdded, object: nil)
    }
} 