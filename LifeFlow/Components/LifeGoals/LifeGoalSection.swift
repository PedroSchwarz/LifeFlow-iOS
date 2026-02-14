//
//  LifeGoalSection.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct LifeGoalSection<Content: View>: View {
    let hasItem: Bool
    let isSelectingItem: Bool
    let onToggleSelection: () -> Void
    let title: String
    let icon: String
    let subtitle: String
    let disabled: Bool
    let color: Color
    @ViewBuilder let content: () -> Content
    
    // Random animation parameters for circle (main shape)
    private let circleDelay = Double.random(in: 0.2...0.8)
    private let circleDuration = Double.random(in: 3.0...4.5)
    private let circleScaleRange = (min: Double.random(in: 0.95...0.98), max: Double.random(in: 1.05...1.5))
    private let circleOffsetRange = (x: Double.random(in: 2...5), y: Double.random(in: 3...6))
    
    // Random animation parameters for capsule (secondary shape)
    private let capsuleDelay = Double.random(in: 0.3...0.9)
    private let capsuleDuration = Double.random(in: 3.5...5.0)
    private let capsuleScaleRange = (min: Double.random(in: 0.96...0.99), max: Double.random(in: 1.03...1.08))
    private let capsuleOffsetRange = (x: Double.random(in: 10...20), y: Double.random(in: 12...22))
    
    // Random animation parameters for rounded rectangle (tertiary shape)
    private let rectDelay = Double.random(in: 0.1...0.6)
    private let rectDuration = Double.random(in: 4.0...5.5)
    private let rectScaleRange = (min: Double.random(in: 0.94...0.97), max: Double.random(in: 1.06...1.10))
    private let rectOffsetRange = (x: Double.random(in: 10...40), y: Double.random(in: 12...30))
    
    var body: some View {
        HStack(spacing: .zero) {
            if hasItem {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.5))
                    .frame(maxWidth: 2, maxHeight: .infinity)
                    .offset(x: -16)
                
                content()
            } else {
                ZStack(alignment: .topLeading) {
                    // Main circle
                    Circle()
                        .fill(color.opacity(1))
                        .frame(width: 120, height: 120)
                        .blur(radius: 10)
                        .phaseAnimator([false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? circleScaleRange.max : circleScaleRange.min)
                                .offset(
                                    x: phase ? -25 + circleOffsetRange.x : -25 - circleOffsetRange.x,
                                    y: phase ? -50 + circleOffsetRange.y : -50 - circleOffsetRange.y
                                )
                        } animation: { phase in
                                .easeInOut(duration: circleDuration).delay(circleDelay)
                        }
                        .ignoresSafeArea(edges: [.top])
                    
                    // Capsule shape (bottom right)
                    Capsule()
                        .fill(color.opacity(0.7))
                        .frame(width: 80, height: 40)
                        .blur(radius: 8)
                        .phaseAnimator([false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? capsuleScaleRange.max : capsuleScaleRange.min)
                                .offset(
                                    x: phase ? 50 + capsuleOffsetRange.x : 50 - capsuleOffsetRange.x,
                                    y: phase ? 120 + capsuleOffsetRange.y : 120 - capsuleOffsetRange.y
                                )
                        } animation: { phase in
                                .easeInOut(duration: capsuleDuration).delay(capsuleDelay)
                        }
                    
                    // Rounded rectangle (middle area)
                    RoundedRectangle(cornerRadius: 20)
                        .fill(color)
                        .frame(width: 90, height: 90)
                        .blur(radius: 12)
                        .phaseAnimator([false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? rectScaleRange.max : rectScaleRange.min)
                                .offset(
                                    x: phase ? 250 + rectOffsetRange.x : 250 - rectOffsetRange.x,
                                    y: phase ? 30 + rectOffsetRange.y : 30 - rectOffsetRange.y
                                )
                        } animation: { phase in
                                .easeInOut(duration: rectDuration).delay(rectDelay)
                        }
                    
                    VStack(alignment: .center, spacing: 12) {
                        Text(title)
                            .font(.title2)
                        
                        Text(subtitle)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button {
                            onToggleSelection()
                        } label: {
                            Image(systemName: isSelectingItem ? "xmark" : "plus")
                                .font(.title2)
                                .contentTransition(.symbolEffect(.replace))
                                .padding(8)
                        }
                        .buttonBorderShape(.circle)
                        .buttonStyle(.glass)
                        .disabled(disabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
                    .padding(.top)
                    .glassEffect(.regular, in: .rect(cornerRadius: 8))
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}
