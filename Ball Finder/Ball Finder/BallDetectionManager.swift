//
//  BallDetectionManager.swift
//  Ball Finder
//
//  Manages camera and ball detection using Vision framework
//

@preconcurrency import AVFoundation
import Vision
import UIKit
import CoreHaptics
import Combine

@MainActor
class BallDetectionManager: NSObject, ObservableObject {
    @Published var detectedBalls: [DetectedBall] = []
    @Published var isScanning = false
    @Published var cameraPermissionGranted = false
    
    let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    private var hapticEngine: CHHapticEngine?
    
    // ML Training
    var trainingManager: MLTrainingManager?
    var useCustomModel: Bool = true
    
    struct DetectedBall: Identifiable {
        let id = UUID()
        let boundingBox: CGRect
        let confidence: Float
    }
    
    override init() {
        super.init()
        setupHaptics()
    }
    
    // MARK: - Camera Setup
    func requestCameraPermission() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        await MainActor.run {
            DiagnosticLogger.shared.log(.info, "Camera permission status: \(status.rawValue)", category: "Camera")
        }
        
        let granted: Bool
        
        switch status {
        case .authorized:
            granted = true
            await MainActor.run {
                DiagnosticLogger.shared.log(.success, "Camera permission granted", category: "Camera")
            }
        case .notDetermined:
            granted = await AVCaptureDevice.requestAccess(for: .video)
            await MainActor.run {
                DiagnosticLogger.shared.log(granted ? .success : .error, "Camera permission: \(granted)", category: "Camera")
            }
        default:
            granted = false
            await MainActor.run {
                DiagnosticLogger.shared.log(.error, "Camera permission denied", category: "Camera")
            }
        }
        
        await MainActor.run {
            self.cameraPermissionGranted = granted
        }
        
        if granted {
            await setupCamera()
        }
    }
    
    private nonisolated func setupCamera() async {
        let session = await captureSession
        let output = await videoOutput
        
        sessionQueue.async {
            session.beginConfiguration()
            
            // Set preset for better performance
            session.sessionPreset = .high
            
            // Add camera input
            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: camera) else {
                session.commitConfiguration()
                return
            }
            
            if session.canAddInput(input) {
                session.addInput(input)
            }
            
            // Add video output
            output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "video.output.queue"))
            output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            
            if session.canAddOutput(output) {
                session.addOutput(output)
            }
            
            session.commitConfiguration()
        }
    }
    
    func startScanning() {
        DiagnosticLogger.shared.log(.info, "Starting camera scan", category: "Detection")
        let session = captureSession
        sessionQueue.async {
            session.startRunning()
        }
        isScanning = true
    }
    
    func stopScanning() {
        DiagnosticLogger.shared.log(.info, "Stopping camera scan", category: "Detection")
        let session = captureSession
        sessionQueue.async {
            session.stopRunning()
        }
        isScanning = false
        detectedBalls = [] // Clear detections when stopping
    }
    
    // MARK: - Haptics
    private func setupHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
        } catch {
            print("Haptic engine error: \(error.localizedDescription)")
        }
    }
    
    private func playHapticFeedback() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
        let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
        
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try hapticEngine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Haptic playback error: \(error.localizedDescription)")
        }
    }
}

// MARK: - Video Processing
extension BallDetectionManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        Task { @MainActor in
            // Use custom training if available and enabled
            if useCustomModel, trainingManager?.modelTrained == true {
                performCustomMLDetection(pixelBuffer: pixelBuffer)
            } else {
                // Fallback to generic circle detection
                performGenericDetection(pixelBuffer: pixelBuffer)
            }
        }
    }
    
    private func performCustomMLDetection(pixelBuffer: CVPixelBuffer) {
        // Convert pixelBuffer to UIImage for feature extraction
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }
        let image = UIImage(cgImage: cgImage)
        
        Task {
            guard let trainingManager = self.trainingManager else { return }
            let result = await trainingManager.matchesTrainedBalls(image: image)
            
            await MainActor.run {
                if result.matches {
                    // For feature matching, we show a center indicator
                    let ball = DetectedBall(
                        boundingBox: CGRect(x: 0.4, y: 0.4, width: 0.2, height: 0.2),
                        confidence: result.confidence
                    )
                    
                    let hadBalls = !self.detectedBalls.isEmpty
                    self.detectedBalls = [ball]
                    
                    if !hadBalls {
                        self.playHapticFeedback()
                    }
                } else {
                    self.detectedBalls = []
                }
            }
        }
    }
    
    private func performGenericDetection(pixelBuffer: CVPixelBuffer) {
        let request = VNDetectContoursRequest { [weak self] request, error in
            guard let self = self,
                  let results = request.results as? [VNContoursObservation] else { return }
            
            self.processContours(results)
        }
        
        request.contrastAdjustment = 1.5
        request.detectsDarkOnLight = true
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        
        do {
            try handler.perform([request])
        } catch {
            print("Vision error: \(error.localizedDescription)")
        }
    }
    
    
    private func processContours(_ contours: [VNContoursObservation]) {
        var balls: [DetectedBall] = []
        
        for contour in contours {
            // Get bounding box from the contour's path
            let path = contour.normalizedPath
            let boundingBox = path.boundingBox
            
            // Check if contour is roughly circular (ball-shaped)
            let aspectRatio = boundingBox.width / boundingBox.height
            
            // Ball should be roughly circular (aspect ratio close to 1)
            // And reasonably sized (not too small, not too large)
            if aspectRatio > 0.7 && aspectRatio < 1.3 &&
               boundingBox.width > 0.05 && boundingBox.width < 0.5 {
                
                let ball = DetectedBall(
                    boundingBox: boundingBox,
                    confidence: contour.confidence
                )
                balls.append(ball)
            }
        }
        
        Task { @MainActor in
            let hadBalls = !self.detectedBalls.isEmpty
            self.detectedBalls = balls
            
            // Haptic feedback when ball is first detected
            if !hadBalls && !balls.isEmpty {
                self.playHapticFeedback()
            }
        }
    }
}

