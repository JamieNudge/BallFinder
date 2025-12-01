//
//  Ball_FinderApp.swift
//  Ball Finder
//
//  Created by Jamie on 23/11/2025.
//

import SwiftUI

@main
struct Ball_FinderApp: App {
    @State private var showingSplash = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                
                if showingSplash {
                    SplashView(isPresented: $showingSplash)
                        .transition(.opacity)
                        .zIndex(999)
                }
            }
        }
    }
}
