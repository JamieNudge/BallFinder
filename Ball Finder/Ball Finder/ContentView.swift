//
//  ContentView.swift
//  Ball Finder
//
//  Find your dog's lost ball using real-time camera detection
//

import SwiftUI

struct ContentView: View {
    @StateObject private var detector = BallDetectionManager()
    @StateObject private var trainingManager = MLTrainingManager()
    @State private var showingPermissionAlert = false
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Scanner Tab
            scannerView
                .tabItem {
                    Label("Scan", systemImage: "camera.viewfinder")
                }
                .tag(0)
            
            // Training Tab
            TrainingView(trainingManager: trainingManager)
                .tabItem {
                    Label("Train", systemImage: "brain.head.profile")
                }
                .tag(1)
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(2)
        }
        .onAppear {
            detector.trainingManager = trainingManager
            DiagnosticLogger.shared.log(.info, "App launched", category: "Lifecycle")
        }
    }
    
    var scannerView: some View {
        ZStack {
            // Camera Feed
            if detector.cameraPermissionGranted && detector.isScanning {
                CameraView(session: detector.captureSession)
                    .ignoresSafeArea()
                
                // Ball Detection Overlays
                GeometryReader { geometry in
                    ForEach(detector.detectedBalls) { ball in
                        BallOverlay(ball: ball, frameSize: geometry.size)
                    }
                }
                .ignoresSafeArea()
                
                // UI Overlay
        VStack {
                    // Header
                    HStack {
                        // Back button when scanning
                        if detector.isScanning {
                            Button(action: {
                                detector.stopScanning()
                                selectedTab = 0 // Stay on scan tab but show start screen
                            }) {
                                HStack {
                                    Image(systemName: "chevron.left")
                                    Text("Back")
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(20)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ball Finder")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.5), radius: 4)
                            
                            if detector.isScanning {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 8, height: 8)
                                    Text("Scanning...")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                }
                                .shadow(color: .black.opacity(0.5), radius: 4)
                            }
                        }
                        
                        Spacer()
                        
                        // Ball count badge
                        if !detector.detectedBalls.isEmpty {
                            Text("\(detector.detectedBalls.count)")
                                .font(.title.bold())
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(Color.green)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Bottom Controls
                    VStack(spacing: 16) {
                        // Status message
                        VStack(spacing: 8) {
                            if detector.detectedBalls.isEmpty && detector.isScanning {
                                Text("Point camera at the ground to find balls")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(12)
                            } else if !detector.detectedBalls.isEmpty {
                                Text("🎾 Ball Found!")
                                    .font(.title.bold())
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.green.opacity(0.8))
                                    .cornerRadius(12)
                            }
                            
                            // Model indicator
                            if trainingManager.modelTrained {
                                HStack {
                                    Image(systemName: "brain.head.profile")
                                    Text("Custom Model Active")
                                }
                                .font(.caption)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.8))
                                .cornerRadius(8)
                            }
                        }
                        
                        // Scan button
                        Button(action: {
                            if detector.isScanning {
                                detector.stopScanning()
                            } else {
                                detector.startScanning()
                            }
                        }) {
                            HStack {
                                Image(systemName: detector.isScanning ? "stop.circle.fill" : "camera.circle.fill")
                                    .font(.title2)
                                Text(detector.isScanning ? "Stop Scanning" : "Start Scanning")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(detector.isScanning ? Color.red : Color.blue)
                            .cornerRadius(16)
                        }
                    }
                    .padding()
                }
                
            } else if !detector.cameraPermissionGranted {
                // Permission request screen
                VStack(spacing: 30) {
                    Image(systemName: "camera.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Ball Finder")
                        .font(.largeTitle.bold())
                    
                    Text("Find your dog's lost ball using your camera")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button(action: {
                        Task {
                            await detector.requestCameraPermission()
                            if !detector.cameraPermissionGranted {
                                showingPermissionAlert = true
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "camera")
                            Text("Enable Camera")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 40)
                }
            } else {
                // Start screen (permission granted, not scanning)
                VStack(spacing: 30) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                    
                    Text("Ball Finder Ready")
                        .font(.largeTitle.bold())
                    
                    Text("Point your camera at the ground to find lost balls")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button(action: {
                        detector.startScanning()
                    }) {
                        HStack {
                            Image(systemName: "camera.circle.fill")
                            Text("Start Scanning")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 40)
                }
            }
        }
        .task {
            await detector.requestCameraPermission()
        }
        .alert("Camera Permission Required", isPresented: $showingPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Please enable camera access in Settings to use Ball Finder.")
        }
    }
}

// MARK: - Ball Overlay
struct BallOverlay: View {
    let ball: BallDetectionManager.DetectedBall
    let frameSize: CGSize
    
    var body: some View {
        let box = convertBoundingBox(ball.boundingBox, frameSize: frameSize)
        
        ZStack {
            // Bounding box
            RoundedRectangle(cornerRadius: box.width / 2)
                .stroke(Color.green, lineWidth: 4)
                .frame(width: box.width, height: box.height)
                .position(x: box.midX, y: box.midY)
            
            // Crosshair
            Circle()
                .stroke(Color.green, lineWidth: 2)
                .frame(width: 20, height: 20)
                .position(x: box.midX, y: box.midY)
            
            // Confidence badge
            Text(String(format: "%.0f%%", ball.confidence * 100))
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(4)
                .background(Color.green)
                .cornerRadius(6)
                .position(x: box.midX, y: box.minY - 20)
        }
        .animation(.easeInOut(duration: 0.2), value: ball.boundingBox)
    }
    
    private func convertBoundingBox(_ box: CGRect, frameSize: CGSize) -> CGRect {
        // Vision coordinates are normalized and flipped
        let x = box.minX * frameSize.width
        let y = (1 - box.maxY) * frameSize.height
        let width = box.width * frameSize.width
        let height = box.height * frameSize.height
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

#Preview {
    ContentView()
}
