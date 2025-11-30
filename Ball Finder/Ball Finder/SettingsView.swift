//
//  SettingsView.swift
//  Ball Finder
//
//  Settings and diagnostics
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var logger = DiagnosticLogger.shared
    @State private var showingShareSheet = false
    @State private var logText = ""
    
    var body: some View {
        NavigationView {
            List {
                // Diagnostics Section
                Section("Diagnostics") {
                    NavigationLink(destination: DiagnosticLogView()) {
                        HStack {
                            Image(systemName: "list.bullet.rectangle")
                                .foregroundColor(.blue)
                            Text("View Diagnostic Log")
                            Spacer()
                            Text("\(logger.logs.count)")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    
                    Button(action: {
                        logText = logger.exportLogs()
                        showingShareSheet = true
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.green)
                            Text("Export & Share Logs")
                        }
                    }
                    
                    Button(action: {
                        logger.clearLogs()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                            Text("Clear Logs")
                        }
                    }
                }
                
                // App Info Section
                Section("App Information") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Device")
                        Spacer()
                        Text(UIDevice.current.model)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("iOS Version")
                        Spacer()
                        Text(UIDevice.current.systemVersion)
                            .foregroundColor(.secondary)
                    }
                }
                
                // About Section
                Section("About") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ball Finder")
                            .font(.headline)
                        Text("AI-powered ball detection with cumulative learning. Train the app on your dog's specific balls for accurate detection in any park!")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Settings")
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [logText])
        }
    }
}

// MARK: - Diagnostic Log View
struct DiagnosticLogView: View {
    @StateObject private var logger = DiagnosticLogger.shared
    @State private var filterLevel: DiagnosticLogger.LogLevel?
    
    var filteredLogs: [DiagnosticLogger.LogEntry] {
        if let filter = filterLevel {
            return logger.logs.filter { $0.level == filter }
        }
        return logger.logs
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Filter buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterButton(title: "All", isSelected: filterLevel == nil) {
                        filterLevel = nil
                    }
                    FilterButton(title: "Info", isSelected: filterLevel == .info) {
                        filterLevel = .info
                    }
                    FilterButton(title: "Success", isSelected: filterLevel == .success) {
                        filterLevel = .success
                    }
                    FilterButton(title: "Warning", isSelected: filterLevel == .warning) {
                        filterLevel = .warning
                    }
                    FilterButton(title: "Error", isSelected: filterLevel == .error) {
                        filterLevel = .error
                    }
                    FilterButton(title: "Debug", isSelected: filterLevel == .debug) {
                        filterLevel = .debug
                    }
                }
                .padding()
            }
            .background(Color.secondary.opacity(0.1))
            
            // Log list
            List(filteredLogs.reversed()) { log in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(log.level.rawValue)
                        Text(log.category)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(4)
                        Spacer()
                        Text(log.formattedTimestamp)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(log.message)
                        .font(.system(.body, design: .monospaced))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Diagnostic Log")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.secondary.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(8)
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
}

