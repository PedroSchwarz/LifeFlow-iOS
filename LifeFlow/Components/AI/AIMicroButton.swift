//
//  AIMicroButton.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import SwiftUI

struct AIMicroButton: View {
    let title: String
    let color: Color
    let isSelected: Bool
    let onPressed: () -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    
    @State private var circleScale: CGFloat = 1.0
    @State private var circleOffset: CGSize = .zero
    @State private var animateScale: Bool = false
    @State private var animateOffset: Bool = false
    private let circleBaseSize: CGFloat = 80
    
    var body: some View {
        Button {
            onPressed()
        } label: {
            VStack {
                Spacer()
                
                Text(title)
                    .font(.body)
                    .foregroundStyle(isSelected ? .primary : .secondary)
                
                Spacer()
            }
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: 100, alignment: .center)
            .overlay(alignment: .topTrailing) {
                // Selection is otherwise shown only by the size of the colored circle.
                if differentiateWithoutColor && isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .padding(8)
                        .accessibilityHidden(true)
                }
            }
            .clipShape(.rect(cornerRadius: 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .glassEffect(in: .rect(cornerRadius: 8))
        .background(
            Circle()
                .fill(color)
                .frame(width: circleBaseSize, height: circleBaseSize)
                .scaleEffect(isSelected ? 1.9 : circleScale * (animateScale ? 1.12 : 0.88))
                .animation(reduceMotion ? nil : .bouncy, value: isSelected)
                .offset(x: circleOffset.width + (animateOffset ? 4 : -4),
                        y: circleOffset.height + (animateOffset ? 4 : -4))
        )
        .clipShape(.rect(cornerRadius: 8))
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

//#Preview {
//    AIMicroButton()
//}
