//
//  MicroGoalsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/01/26.
//

import SwiftUI

struct MicroGoalsSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let onNavigate: (Routes) -> Void
    
    var body: some View {
        NavigationStack {
            List {
                LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 8, alignment: .top), count: 2)) {
                    MicroGoalBox(
                        title: "Places Goals",
                        subtitle: "Places you want to visit or live in.",
                        color: .places,
                        onNavigate: {
                            onNavigate(.placesGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Career Goals",
                        subtitle: "Positions, Companies or Seniority you want to achieve.",
                        color: .career,
                        onNavigate: {
                            onNavigate(.careerGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Financial Goals",
                        subtitle: "Income, Savings and Investments you want to make.",
                        color: .financial,
                        onNavigate: {
                            onNavigate(.financialGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Goods Goals",
                        subtitle: "Important Goods you want in your life.",
                        color: .goods,
                        onNavigate: {
                            onNavigate(.goodsGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Skills Goals",
                        subtitle: "Skills you want to develop or improve.",
                        color: .skills,
                        onNavigate: {
                            onNavigate(.skillsGoals)
                            dismiss()
                        }
                    )
                }
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
            .navigationTitle("Micro Goals")
            .navigationSubtitle("Manage your micro goals and link them together later.")
        }
    }
}
