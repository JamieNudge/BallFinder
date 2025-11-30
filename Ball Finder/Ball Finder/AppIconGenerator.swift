//
//  AppIconGenerator.swift
//  Ball Finder
//
//  Generate a tennis ball icon
//

import SwiftUI

struct TennisBallIcon: View {
    var body: some View {
        ZStack {
            // Background
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.8, green: 0.95, blue: 0.2), Color(red: 0.7, green: 0.85, blue: 0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Tennis ball seam curves
            Path { path in
                // Left curve
                path.move(to: CGPoint(x: 50, y: 20))
                path.addQuadCurve(
                    to: CGPoint(x: 50, y: 180),
                    control: CGPoint(x: 10, y: 100)
                )
                
                // Right curve
                path.move(to: CGPoint(x: 150, y: 20))
                path.addQuadCurve(
                    to: CGPoint(x: 150, y: 180),
                    control: CGPoint(x: 190, y: 100)
                )
            }
            .stroke(Color.white, lineWidth: 4)
            
            // Shadow for depth
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.clear, Color.black.opacity(0.2)],
                        center: .center,
                        startRadius: 70,
                        endRadius: 100
                    )
                )
        }
        .frame(width: 200, height: 200)
    }
}

// Preview for generating icon
struct AppIconPreview: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Ball Finder Icon")
                .font(.title.bold())
            
            TennisBallIcon()
            
            Text("Screenshot this and use as app icon!")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

#Preview {
    AppIconPreview()
}

