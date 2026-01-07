//
//  ContentView.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        LifeGoalsScreen()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            CareerGoal.self,
            FinancialGoal.self,
            GoodGoal.self,
            PlaceGoal.self,
            SkillGoal.self,
            LifeGoal.self
        ], inMemory: true)
}
