//
//  LifeGoalDatesHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI

struct LifeGoalDatesHeader: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let startDate: Date
    let endDate: Date
    
    var body: some View {
        Text("From **\(startDate, format: .dateTime.day().month(.abbreviated).year())** to **\(endDate, format: .dateTime.day().month(.abbreviated).year())**")
            .font(.headline)
            .foregroundStyle(.secondary)
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
            .minimumScaleFactor(0.7)
            .allowsTightening(true)
    }
}

#Preview {
    LifeGoalDatesHeader(startDate: .now, endDate: .now)
}
