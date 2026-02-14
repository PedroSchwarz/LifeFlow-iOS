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
        Text("From **\(startDate, format: .dateTime.day().month().year())** to **\(endDate, format: .dateTime.day().month().year())**")
            .font(.title2)
            .foregroundStyle(.secondary)
    }
}

#Preview {
    LifeGoalDatesHeader(startDate: .now, endDate: .now)
}
