//
//  TrainingView.swift
//  Ball Finder
//
//  UI for training custom ball detection model
//

import SwiftUI
import PhotosUI

struct TrainingView: View {
    @ObservedObject var trainingManager: MLTrainingManager
    @State private var selectedBallItems: [PhotosPickerItem] = []
    @State private var selectedBackgroundItems: [PhotosPickerItem] = []
    @State private var showingTrainingAlert = false
    @State private var trainingError: Error?
    @State private var showingBallGuidance = false
    @State private var showingBackgroundGuidance = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Train Your Ball Detector")
                            .font(.title.bold())
                        
                        Text("Add photos of ANY balls - the model learns them all!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        if trainingManager.modelTrained {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Model trained on \(trainingManager.trainingImages.count) images")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding()
                    
                    // Training Stats
                    HStack(spacing: 20) {
                        StatCard(
                            title: "Ball Photos",
                            count: trainingManager.ballImageCount,
                            target: 10,
                            color: .green
                        )
                        
                        StatCard(
                            title: "Non-Ball Photos",
                            count: trainingManager.nonBallImageCount,
                            target: 10,
                            color: .red
                        )
                    }
                    .padding(.horizontal)
                    
                    // Instructions
                    InstructionsCard()
                    
                    // Add Photos Buttons
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            PhotosPicker(selection: $selectedBallItems, maxSelectionCount: 20, matching: .images) {
                                HStack {
                                    Image(systemName: "photo.badge.plus")
                                    Text("Add Ball Photos")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            .onChange(of: selectedBallItems) { _, newItems in
                                loadBallImages(from: newItems)
                            }
                            
                            Button(action: { showingBallGuidance = true }) {
                                Image(systemName: "questionmark.circle")
                                    .font(.title2)
                                    .foregroundColor(.green)
                            }
                        }
                        
                        HStack(spacing: 12) {
                            PhotosPicker(selection: $selectedBackgroundItems, maxSelectionCount: 20, matching: .images) {
                                HStack {
                                    Image(systemName: "photo.badge.plus")
                                    Text("Add Background Photos")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            .onChange(of: selectedBackgroundItems) { _, newItems in
                                loadBackgroundImages(from: newItems)
                            }
                            
                            Button(action: { showingBackgroundGuidance = true }) {
                                Image(systemName: "questionmark.circle")
                                    .font(.title2)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Training Images Grid
                    if !trainingManager.trainingImages.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Training Images (\(trainingManager.trainingImages.count))")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                                ForEach(trainingManager.trainingImages) { image in
                                    TrainingImageCell(image: image, onDelete: {
                                        trainingManager.removeImage(image)
                                    })
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Train Button
                    VStack(spacing: 12) {
                        if trainingManager.isTraining {
                            VStack(spacing: 8) {
                                ProgressView(value: trainingManager.trainingProgress)
                                    .progressViewStyle(.linear)
                                
                                Text("Training... \(Int(trainingManager.trainingProgress * 100))%")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                        } else {
                            Button(action: {
                                Task {
                                    do {
                                        try await trainingManager.trainModel()
                                        showingTrainingAlert = true
                                    } catch {
                                        trainingError = error
                                        showingTrainingAlert = true
                                    }
                                }
                            }) {
                                HStack {
                                    Image(systemName: "brain")
                                    Text("Train Model")
                                }
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(trainingManager.canTrain ? Color.blue : Color.gray)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            .disabled(!trainingManager.canTrain)
                            
                            if !trainingManager.canTrain {
                                if trainingManager.modelTrained {
                                    Text("Add at least 1 ball photo and 1 background photo to re-train")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                } else {
                                    Text("Need \(10 - trainingManager.ballImageCount) more ball photos and \(10 - trainingManager.nonBallImageCount) more non-ball photos to start")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        // Model Status
                        if trainingManager.modelTrained {
                            VStack(spacing: 8) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Custom model active")
                                        .font(.caption.bold())
                                    
                                    Spacer()
                                    
                                    Button("Delete Model & Data") {
                                        trainingManager.deleteModel()
                                    }
                                    .font(.caption)
                                    .foregroundColor(.red)
                                }
                                
                                Text("Add more photos anytime and re-train to improve!")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        // Clear All Button
                        if !trainingManager.trainingImages.isEmpty {
                            Button(action: {
                                trainingManager.clearAllImages()
                            }) {
                                Text("Clear All Images")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Train Model")
            .navigationBarTitleDisplayMode(.inline)
        }
        .alert(trainingError == nil ? "Training Complete!" : "Training Failed", isPresented: $showingTrainingAlert) {
            Button("OK") {
                trainingError = nil
            }
        } message: {
            if let error = trainingError {
                Text(error.localizedDescription)
            } else {
                Text("Your custom ball detector is now active!")
            }
        }
        .fullScreenCover(isPresented: $showingBallGuidance) {
            PhotoGuidanceView(photoType: .ball, isPresented: $showingBallGuidance)
        }
        .fullScreenCover(isPresented: $showingBackgroundGuidance) {
            PhotoGuidanceView(photoType: .notBall, isPresented: $showingBackgroundGuidance)
        }
    }
    
    private func loadBallImages(from items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        
        Task {
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        trainingManager.addBallImage(image)
                    }
                }
            }
            await MainActor.run {
                selectedBallItems = []
            }
        }
    }
    
    private func loadBackgroundImages(from items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        
        Task {
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        trainingManager.addNonBallImage(image)
                    }
                }
            }
            await MainActor.run {
                selectedBackgroundItems = []
            }
        }
    }
    
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let count: Int
    let target: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text("\(count)/\(target)")
                .font(.title.bold())
                .foregroundColor(count >= target ? color : .secondary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            ProgressView(value: Double(count), total: Double(target))
                .tint(color)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Instructions Card
struct InstructionsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How Cumulative Training Works:")
                .font(.headline)
            
            InstructionRow(number: "1", text: "Add 10+ photos of ANY ball (tennis, rubber, etc.)")
            InstructionRow(number: "2", text: "CRITICAL: Include partially hidden balls (half in grass!)")
            InstructionRow(number: "3", text: "Add 10+ photos of grass/ground WITHOUT balls")
            InstructionRow(number: "4", text: "Tap 'Train Model' - it learns ALL photos!")
            InstructionRow(number: "5", text: "Keep adding more balls over time - model gets smarter!")
            
            VStack(alignment: .leading, spacing: 4) {
                Text("💡 The model remembers everything you teach it!")
                    .font(.caption.bold())
                    .foregroundColor(.blue)
                Text("🌿 Partially hidden = Real-world finding!")
                    .font(.caption.bold())
                    .foregroundColor(.green)
            }
            .padding(.top, 4)
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct InstructionRow: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Color.blue)
                .clipShape(Circle())
            
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Training Image Cell
struct TrainingImageCell: View {
    let image: MLTrainingManager.TrainingImage
    let onDelete: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image.image)
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
                .clipped()
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(image.label == "ball" ? Color.green : Color.red, lineWidth: 2)
                )
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.white)
                    .background(Circle().fill(Color.black.opacity(0.6)))
            }
            .offset(x: 8, y: -8)
        }
    }
}

#Preview {
    TrainingView(trainingManager: MLTrainingManager())
}

