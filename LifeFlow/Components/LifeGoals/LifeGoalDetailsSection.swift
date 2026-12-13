//
//  GoalCircle.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalDetailsSection<Content: View>: View {
    let color: Color
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
                
                Text(title)
                    .font(.title3)
                    .accessibilityAddTraits(.isHeader)
                
                Spacer()
            }
            
            content
        }
    }
}
