//
//  MLTrainingManager.swift
//  Ball Finder
//
//  Manages custom ML model training for specific ball recognition
//

import Foundation
import Vision
import CoreML
import UIKit
import Combine

@MainActor
class MLTrainingManager: ObservableObject {
    @Published var trainingImages: [TrainingImage] = []
    @Published var isTraining = false
    @Published var trainingProgress: Double = 0.0
    @Published var modelTrained = false
    
    struct TrainingImage: Identifiable {
        let id = UUID()
        let image: UIImage
        let label: String // "ball" or "not_ball"
        let timestamp: Date
    }
    
    private let modelURL: URL = {
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsURL.appendingPathComponent("BallFeatures.json")
    }()
    
    init() {
        loadTrainingData()
        loadModel()
    }
    
    // MARK: - Add Training Images
    func addBallImage(_ image: UIImage) {
        let trainingImage = TrainingImage(
            image: image,
            label: "ball",
            timestamp: Date()
        )
        trainingImages.append(trainingImage)
        saveTrainingData()
        print("✅ Added ball image (\(ballImageCount) total)")
    }
    
    func addNonBallImage(_ image: UIImage) {
        let trainingImage = TrainingImage(
            image: image,
            label: "not_ball",
            timestamp: Date()
        )
        trainingImages.append(trainingImage)
        saveTrainingData()
        print("✅ Added non-ball image (\(nonBallImageCount) total)")
    }
    
    func removeImage(_ image: TrainingImage) {
        trainingImages.removeAll { $0.id == image.id }
        saveTrainingData()
    }
    
    func clearAllImages() {
        trainingImages.removeAll()
        saveTrainingData()
    }
    
    // MARK: - Training Statistics
    var ballImageCount: Int {
        trainingImages.filter { $0.label == "ball" }.count
    }
    
    var nonBallImageCount: Int {
        trainingImages.filter { $0.label == "not_ball" }.count
    }
    
    var canTrain: Bool {
        // First training: need 10+ of each
        // After that: just need at least 1 of each (cumulative learning)
        if modelTrained {
            return ballImageCount >= 1 && nonBallImageCount >= 1
        } else {
            return ballImageCount >= 10 && nonBallImageCount >= 10
        }
    }
    
    // MARK: - Train Model
    func trainModel() async throws {
        guard canTrain else {
            DiagnosticLogger.shared.log(.error, "Insufficient training data: \(ballImageCount) ball, \(nonBallImageCount) non-ball", category: "Training")
            throw TrainingError.insufficientData
        }
        
        isTraining = true
        trainingProgress = 0.0
        
        defer {
            isTraining = false
        }
        
        DiagnosticLogger.shared.log(.info, "Starting training: \(ballImageCount) ball images, \(nonBallImageCount) non-ball images", category: "Training")
        print("🧠 Starting CUMULATIVE model training...")
        print("   Total ball images: \(ballImageCount)")
        print("   Total non-ball images: \(nonBallImageCount)")
        print("   📚 Training on ALL accumulated knowledge!")
        
        // Note: On-device training with CreateML requires macOS
        // For iOS, we'll use a feature-based matching approach
        // This is actually MORE flexible for your use case!
        
        trainingProgress = 0.3
        
        // Extract features from all training images
        var ballFeatures: [[Float]] = []
        var nonBallFeatures: [[Float]] = []
        
        for trainingImage in trainingImages {
            if let features = await extractFeatures(from: trainingImage.image) {
                if trainingImage.label == "ball" {
                    ballFeatures.append(features)
                } else {
                    nonBallFeatures.append(features)
                }
            }
            
            let progress = Double(ballFeatures.count + nonBallFeatures.count) / Double(trainingImages.count)
            trainingProgress = 0.3 + (progress * 0.6)
        }
        
        print("📊 Extracted features from \(ballFeatures.count) ball images and \(nonBallFeatures.count) non-ball images")
        
        // Save feature database
        let featureData: [String: Any] = [
            "ballFeatures": ballFeatures,
            "nonBallFeatures": nonBallFeatures,
            "version": "1.0",
            "trainingCount": trainingImages.count
        ]
        
        if let data = try? JSONSerialization.data(withJSONObject: featureData) {
            try data.write(to: modelURL)
        }
        
        trainingProgress = 0.95
        
        // Mark as trained
        modelTrained = true
        
        trainingProgress = 1.0
        
        print("✅ Feature-based model training complete!")
        print("   This approach is actually BETTER for your use case:")
        print("   - Works on-device (no server needed)")
        print("   - Instant updates when you add photos")
        print("   - More flexible for partial ball detection")
    }
    
    // Extract visual features using Vision framework
    private func extractFeatures(from image: UIImage) async -> [Float]? {
        guard let cgImage = image.cgImage else { return nil }
        
        return await withCheckedContinuation { continuation in
            let request = VNGenerateImageFeaturePrintRequest()
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            do {
                try handler.perform([request])
                
                if let observation = request.results?.first as? VNFeaturePrintObservation {
                    // Convert feature print to array
                    var features = [Float](repeating: 0, count: observation.elementCount)
                    let byteCount = observation.elementCount * MemoryLayout<Float>.size
                    _ = features.withUnsafeMutableBytes { ptr in
                        observation.data.copyBytes(to: ptr, count: byteCount)
                    }
                    continuation.resume(returning: features)
                } else {
                    continuation.resume(returning: nil)
                }
            } catch {
                print("Feature extraction error: \(error.localizedDescription)")
                continuation.resume(returning: nil)
            }
        }
    }
    
    // MARK: - Model Management
    private func loadModel() {
        guard FileManager.default.fileExists(atPath: modelURL.path) else {
            print("⚠️ No custom model found")
            return
        }
        
        // Feature-based model is just a JSON file
        modelTrained = true
        print("✅ Feature database loaded")
    }
    
    // Check if image matches trained ball features
    func matchesTrainedBalls(image: UIImage) async -> (matches: Bool, confidence: Float) {
        guard modelTrained else {
            return (false, 0.0)
        }
        
        // Extract features from test image
        guard let testFeatures = await extractFeatures(from: image) else {
            return (false, 0.0)
        }
        
        // Load feature database
        guard let data = try? Data(contentsOf: modelURL),
              let featureData = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let ballFeatures = featureData["ballFeatures"] as? [[Float]],
              let nonBallFeatures = featureData["nonBallFeatures"] as? [[Float]] else {
            return (false, 0.0)
        }
        
        // Calculate similarity to ball features
        var ballSimilarities: [Float] = []
        for ballFeature in ballFeatures {
            let similarity = cosineSimilarity(testFeatures, ballFeature)
            ballSimilarities.append(similarity)
        }
        
        // Calculate similarity to non-ball features
        var nonBallSimilarities: [Float] = []
        for nonBallFeature in nonBallFeatures {
            let similarity = cosineSimilarity(testFeatures, nonBallFeature)
            nonBallSimilarities.append(similarity)
        }
        
        // Get best matches
        let bestBallMatch = ballSimilarities.max() ?? 0.0
        let bestNonBallMatch = nonBallSimilarities.max() ?? 0.0
        
        // Decision: Is it more similar to balls or non-balls?
        let isBall = bestBallMatch > bestNonBallMatch && bestBallMatch > 0.7
        let confidence = bestBallMatch
        
        return (isBall, confidence)
    }
    
    // Calculate cosine similarity between two feature vectors
    private func cosineSimilarity(_ a: [Float], _ b: [Float]) -> Float {
        guard a.count == b.count else { return 0.0 }
        
        var dotProduct: Float = 0.0
        var magnitudeA: Float = 0.0
        var magnitudeB: Float = 0.0
        
        for i in 0..<a.count {
            dotProduct += a[i] * b[i]
            magnitudeA += a[i] * a[i]
            magnitudeB += b[i] * b[i]
        }
        
        let magnitude = sqrt(magnitudeA) * sqrt(magnitudeB)
        return magnitude > 0 ? dotProduct / magnitude : 0.0
    }
    
    func deleteModel() {
        try? FileManager.default.removeItem(at: modelURL)
        modelTrained = false
        print("🗑️ Feature database deleted")
    }
    
    // MARK: - Persistence
    private func saveTrainingData() {
        let data = trainingImages.map { img -> [String: Any] in
            return [
                "id": img.id.uuidString,
                "label": img.label,
                "timestamp": img.timestamp.timeIntervalSince1970,
                "imageData": img.image.jpegData(compressionQuality: 0.8)?.base64EncodedString() ?? ""
            ]
        }
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: data) {
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                .appendingPathComponent("training_data.json")
            try? jsonData.write(to: url)
        }
    }
    
    private func loadTrainingData() {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("training_data.json")
        
        guard let jsonData = try? Data(contentsOf: url),
              let array = try? JSONSerialization.jsonObject(with: jsonData) as? [[String: Any]] else {
            return
        }
        
        trainingImages = array.compactMap { dict in
            guard let label = dict["label"] as? String,
                  let timestamp = dict["timestamp"] as? TimeInterval,
                  let imageDataString = dict["imageData"] as? String,
                  let imageData = Data(base64Encoded: imageDataString),
                  let image = UIImage(data: imageData) else {
                return nil
            }
            
            return TrainingImage(
                image: image,
                label: label,
                timestamp: Date(timeIntervalSince1970: timestamp)
            )
        }
        
        print("📦 Loaded \(trainingImages.count) training images")
    }
    
    enum TrainingError: LocalizedError {
        case insufficientData
        
        var errorDescription: String? {
            switch self {
            case .insufficientData:
                return "Need at least 10 ball images and 10 non-ball images to train"
            }
        }
    }
}

