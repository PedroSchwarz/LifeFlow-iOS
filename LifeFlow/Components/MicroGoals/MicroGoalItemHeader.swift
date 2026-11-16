//
//  MicroGoalItemHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct MicroGoalItemHeader: View {
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    let dueDate: Date
    let isLinked: Bool
    let aiGenerated: Bool
    
    var body: some View {
        HStack {
            if subscriptionService.isPremium && aiGenerated {
                AnimatedMeshGradient()
                    .mask {
                        Image(systemName: "sparkles")
                    }
                    .frame(width: 18, height: 18)
                    .clipped()
                    .accessibilityElement()
                    .accessibilityLabel(String(localized: ".aiGenerated", defaultValue: "AI Generated"))
            }
            
            Text(dueDate, format: .dateTime.month(.abbreviated).year())
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            if subscriptionService.isPremium && isLinked {
                Image(systemName: "staroflife")
                    .foregroundStyle(.app)
                    .accessibilityLabel(String(localized: ".linkedToLifeGoal", defaultValue: "Linked to a Life Goal"))
            }
        }
    }
}

#Preview {
    MicroGoalItemHeader(dueDate: .now, isLinked: false, aiGenerated: false)
}
