//
//  LifeGoalDatesHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI

struct LifeGoalDatesHeader: View {
    let startDate: Date
    let endDate: Date
    
    var body: some View {
        HStack(spacing: 4) {
            Text("From")
            Text(startDate, format: .dateTime.day().month().year())
                .bold()
            Text("to")
            Text(endDate, format: .dateTime.day().month().year())
                .bold()
        }
        .font(.title2)
        .foregroundStyle(.secondary)
    }
}

#Preview {
    LifeGoalDatesHeader(startDate: .now, endDate: .now)
}
