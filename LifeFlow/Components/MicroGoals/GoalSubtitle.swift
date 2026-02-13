//
//  GoalSubtitle.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoalSubtitle: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.title3)
            .foregroundStyle(.secondary)
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

#Preview {
    GoalSubtitle(title: "Track any place you want to visit and/or life in throughout your life.")
}
