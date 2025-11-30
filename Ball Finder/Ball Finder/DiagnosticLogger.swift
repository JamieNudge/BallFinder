//
//  DiagnosticLogger.swift
//  Ball Finder
//
//  Diagnostic logging system for troubleshooting
//

import Foundation
import Combine
import UIKit

@MainActor
class DiagnosticLogger: ObservableObject {
    @Published var logs: [LogEntry] = []
    
    static let shared = DiagnosticLogger()
    
    struct LogEntry: Identifiable {
        let id = UUID()
        let timestamp: Date
        let level: LogLevel
        let message: String
        let category: String
        
        var formattedTimestamp: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm:ss.SSS"
            return formatter.string(from: timestamp)
        }
    }
    
    enum LogLevel: String {
        case info = "ℹ️"
        case success = "✅"
        case warning = "⚠️"
        case error = "❌"
        case debug = "🔍"
    }
    
    private init() {
        log(.info, "Diagnostic Logger initialized", category: "System")
    }
    
    func log(_ level: LogLevel, _ message: String, category: String = "General") {
        let entry = LogEntry(
            timestamp: Date(),
            level: level,
            message: message,
            category: category
        )
        logs.append(entry)
        
        // Keep only last 500 logs
        if logs.count > 500 {
            logs.removeFirst(logs.count - 500)
        }
        
        // Also print to console
        print("[\(category)] \(level.rawValue) \(message)")
    }
    
    func exportLogs() -> String {
        var export = "Ball Finder Diagnostic Log\n"
        export += "Generated: \(Date())\n"
        export += "iOS Version: \(UIDevice.current.systemVersion)\n"
        export += "Device: \(UIDevice.current.model)\n"
        export += "\n"
        export += String(repeating: "=", count: 60)
        export += "\n\n"
        
        for log in logs {
            export += "[\(log.formattedTimestamp)] [\(log.category)] \(log.level.rawValue) \(log.message)\n"
        }
        
        return export
    }
    
    func clearLogs() {
        logs.removeAll()
        log(.info, "Logs cleared", category: "System")
    }
}

