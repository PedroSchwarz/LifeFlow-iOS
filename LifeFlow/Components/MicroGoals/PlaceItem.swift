//
//  PlaceItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct PlaceItem: View {
    let place: PlaceGoal
    let isLocked: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isLocked == false {
                MicroGoalItemHeader(
                    dueDate: place.dueDate,
                    isLinked: place.isLinked,
                    aiGenerated: place.aiGenerated
                )
            }
            
            Text(place.name)
                .font(isLocked ? .title3 : .largeTitle)
            
            if isLocked == false, place.notes.isEmpty == false {
                Text(place.notes)
                    .foregroundStyle(.secondary)
            }
            
            GoalImagePreview(data: place.image, maxHeight: isLocked ? 100 : .infinity)
        }
        .disabled(isLocked)
        .opacity(isLocked ? 0.5 : 1)
        .if(isLocked) {
            $0.overlay(alignment: .topTrailing, content: {
                Image(systemName: "lock")
                    .foregroundStyle(.goods)
                    .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
            })
        }
        .accessibilityElement(children: .combine)
    }
}
