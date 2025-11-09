//
//  Config.swift
//  MoneyGramm
//
//  Created by Mac on 07/07/25.
//

import Foundation

#if canImport(Supabase)
import Supabase
#endif

enum Config {
    // Ваши реальные значения Supabase
    static let supabaseURL = "https://mychlqklujobmqjwwpol.supabase.co"
    static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im15Y2hscWtsdWpvYm1xand3cG9sIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTEyNzkxMzMsImV4cCI6MjA2Njg1NTEzM30.xvhddsBBozPoVWt0KIfBXUI-dLNZKmLTSSPntQ0aGL4"
}

// MARK: - Environment Configuration
extension Config {
    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
} 