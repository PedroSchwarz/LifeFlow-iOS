//
//  MicroGoalItemHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct MicroGoalItemHeader: View {
    @State private var subscriptionService = SubscriptionsService.shared
    
    let dueDate: Date
    let isLinked: Bool
    
    var body: some View {
        HStack {
            Text(dueDate, format: .dateTime.month().year())
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            if subscriptionService.isPremium && isLinked {
                Image(systemName: "staroflife")
                    .foregroundStyle(.app)
            }
        }
    }
}

#Preview {
    MicroGoalItemHeader(dueDate: .now, isLinked: false)
}
