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
    let subtitle: String
    let disabled: Bool
    let color: Color
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        HStack(spacing: 20) {
            if hasItem {
                GoalTimeline(centered: false, color: color)
                
                content()
            } else {
                Button {
                    onToggleSelection()
                } label: {
                    VStack {
                        if isSelectingItem {
                            Image(systemName: "xmark")
                        } else {
                            Text(title)
                                .font(.title3)
                                .bold()
                                .monospaced()
                            
                            if disabled {
                                Text(subtitle)
                                    .font(.headline)
                                    .multilineTextAlignment(.center)
                                    .monospaced()
                            }
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, minHeight: 150, alignment: .center)
                    .background {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                color.opacity(0.3),
                                style: StrokeStyle(
                                    lineWidth: 3,
                                    dash: [10, 5]
                                )
                            )
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .glassEffect(in: .rect(cornerRadius: 8))
                .disabled(disabled)
            }
        }
    }
}
