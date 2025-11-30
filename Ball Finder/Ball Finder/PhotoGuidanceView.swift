//
//  PhotoGuidanceView.swift
//  Ball Finder
//
//  Guidance overlay for taking training photos
//

import SwiftUI

struct PhotoGuidanceView: View {
    let photoType: PhotoType
    @Binding var isPresented: Bool
    
    enum PhotoType {
        case ball
        case notBall
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
            }
            .padding()
            
            Spacer()
            
            // Guidance Card
            VStack(spacing: 16) {
                Image(systemName: photoType == .ball ? "tennis.racket.circle.fill" : "photo.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(photoType == .ball ? .green : .red)
                
                Text(photoType == .ball ? "Taking Ball Photos" : "Taking Background Photos")
                    .font(.title.bold())
                
                if photoType == .ball {
                    VStack(alignment: .leading, spacing: 12) {
                        GuidanceRow(icon: "camera.rotate", text: "Take from ALL angles - top, side, bottom")
                        GuidanceRow(icon: "eye.slash", text: "IMPORTANT: Partially hidden - half in grass, behind leaves")
                        GuidanceRow(icon: "circle.lefthalf.filled", text: "Only part visible - this is how you'll find lost balls!")
                        GuidanceRow(icon: "sun.max", text: "Different lighting - sunny, shady, cloudy")
                        GuidanceRow(icon: "arrow.up.left.and.arrow.down.right", text: "Different distances - close up and far away")
                        GuidanceRow(icon: "leaf", text: "Different backgrounds - grass, dirt, concrete")
                        GuidanceRow(icon: "drop", text: "Different conditions - dry, wet, muddy")
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        GuidanceRow(icon: "photo", text: "Just grass/ground - NO balls visible")
                        GuidanceRow(icon: "leaf", text: "Different grass types and colors")
                        GuidanceRow(icon: "sun.max", text: "Different lighting conditions")
                        GuidanceRow(icon: "circle.slash", text: "Include leaves, sticks, shadows")
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                }
                
                Text("💡 More variety = Smarter model!")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding(.top)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .padding()
            
            Spacer()
        }
        .background(Color.black.opacity(0.8))
    }
}

struct GuidanceRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    PhotoGuidanceView(photoType: .ball, isPresented: .constant(true))
}

