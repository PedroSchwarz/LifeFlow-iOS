//
//  GoalTimeline.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoalTimeline: View {
    var centered: Bool = false
    let color: Color
    
    var body: some View {
        VStack {
            if centered {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.5))
                    .frame(maxWidth: 2, maxHeight: .infinity)
            }
            
            Circle()
                .stroke(color, lineWidth: 2)
                .frame(width: 10, height: 10)
            
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.5))
                .frame(maxWidth: 2, maxHeight: .infinity)
        }
    }
}

#Preview {
    GoalTimeline(centered: false, color: .red)
}
