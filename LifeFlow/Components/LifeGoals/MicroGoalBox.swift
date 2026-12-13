//
//  MicroGoalBox.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct MicroGoalBox: View {
    let title: String
    let subtitle: String
    let color: Color
    let onNavigate: () -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var circleScale: CGFloat = 1.0
    @State private var circleOffset: CGSize = .zero
    @State private var animateScale: Bool = false
    @State private var animateOffset: Bool = false
    private let circleBaseSize: CGFloat = 80
    
    var body: some View {
        Button {
            onNavigate()
        } label: {
            VStack(alignment: .leading) {
                Text(title)
                    .font(.title2)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
            .clipShape(.rect(cornerRadius: 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .glassEffect(in: .rect(cornerRadius: 8))
        .background(
            Circle()
                .fill(color)
                .frame(width: circleBaseSize, height: circleBaseSize)
                .scaleEffect(circleScale * (animateScale ? 1.12 : 0.88))
                .offset(x: circleOffset.width + (animateOffset ? 4 : -4),
                        y: circleOffset.height + (animateOffset ? 4 : -4))
        )
        .clipped()
        .onAppear {
            // Random scale between 0.8 and 1.2
            circleScale = .random(in: 0.8...1.2)
            
            // Compute max offset such that no more than 50% of the circle is hidden.
            // For a circle of radius r, an offset up to r keeps at least half visible along that axis.
            let radius = (circleBaseSize * circleScale) / 2
            let maxAxisOffset = radius // allow up to one radius in any direction
            let randomX = CGFloat.random(in: -maxAxisOffset...maxAxisOffset)
            let randomY = CGFloat.random(in: -maxAxisOffset...maxAxisOffset)
            
            // Animate the appearance for a subtle effect
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                circleOffset = CGSize(width: randomX, height: randomY)
            }
            
            // Skip the infinite pulsing animations when Reduce Motion is enabled.
            guard reduceMotion == false else { return }
            
            // Start infinite pulsing animation for scale with dynamic delay (more aggressive)
            let scaleDuration: Double = 1.6
            let scaleDelay = Double.random(in: 0.0...0.8)
            withAnimation(.easeInOut(duration: scaleDuration).delay(scaleDelay).repeatForever(autoreverses: true)) {
                animateScale.toggle()
            }
            
            // Start gentle pulsing animation for offset with dynamic delay (conservative)
            let offsetDuration: Double = 2.4
            let offsetDelay = Double.random(in: 0.0...0.8)
            withAnimation(.easeInOut(duration: offsetDuration).delay(offsetDelay).repeatForever(autoreverses: true)) {
                animateOffset.toggle()
            }
        }
    }
}
