//
//  SplashView.swift
//  Ball Finder
//
//  Animated splash screen with ball hiding behind leaves
//

import SwiftUI

struct SplashView: View {
    @Binding var isPresented: Bool
    @State private var ballOffset: CGFloat = -200
    @State private var leafOpacity: Double = 0.0
    @State private var leafScale: CGFloat = 0.5
    @State private var showTitle = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(red: 0.9, green: 0.95, blue: 0.9), Color.white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Animation area
                ZStack {
                    // Ball
                    Text("🎾")
                        .font(.system(size: 120))
                        .offset(x: ballOffset, y: 0)
                        .zIndex(1)
                    
                    // Leaves that appear
                    HStack(spacing: -20) {
                        Text("🍃")
                            .font(.system(size: 80))
                            .rotationEffect(.degrees(-20))
                        Text("🍂")
                            .font(.system(size: 70))
                            .rotationEffect(.degrees(15))
                        Text("🍃")
                            .font(.system(size: 75))
                            .rotationEffect(.degrees(-10))
                    }
                    .opacity(leafOpacity)
                    .scaleEffect(leafScale)
                    .offset(x: 20, y: 10)
                    .zIndex(2)
                }
                .frame(height: 150)
                
                // Title
                if showTitle {
                    VStack(spacing: 12) {
                        Text("Ball Finder")
                            .font(.system(size: 36, weight: .bold))
                            .transition(.opacity)
                        
                        Text("Find Your Lost Balls")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .transition(.opacity)
                    }
                }
                
                Spacer()
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // Phase 1: Ball rolls in (0-1.0s) - slightly slower
        withAnimation(.easeOut(duration: 1.0)) {
            ballOffset = 0
        }
        
        // Phase 2: Leaves appear and grow (1.0-1.8s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                leafOpacity = 1.0
                leafScale = 1.0
            }
        }
        
        // Phase 3: Title appears (1.8-2.5s) - hold longer
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.easeIn(duration: 0.5)) {
                showTitle = true
            }
        }
        
        // Phase 4: Hold the full scene (2.5-3.5s) - let user see it
        // Phase 5: Dismiss (3.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            withAnimation(.easeOut(duration: 0.4)) {
                isPresented = false
            }
        }
    }
}

#Preview {
    SplashView(isPresented: .constant(true))
}

