//
//  PlaceItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct PlaceItem: View {
    let place: PlaceGoal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MicroGoalItemHeader(
                dueDate: place.dueDate,
                isLinked: place.isLinked,
                aiGenerated: place.aiGenerated
            )
            
            Text(place.name)
                .font(.largeTitle)
            
            if place.notes.isEmpty == false {
                Text(place.notes)
                    .foregroundStyle(.secondary)
            }
            
            GoalImagePreview(data: place.image, maxHeight: .infinity)
        }
    }
}
