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
                        title: "Places",
                        subtitle: "Where you want to go or live.",
                        color: .places,
                        onNavigate: {
                            onNavigate(.placesGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Career",
                        subtitle: "Roles, companies, and milestones.",
                        color: .career,
                        onNavigate: {
                            onNavigate(.careerGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Finances",
                        subtitle: "Income, savings, and investments.",
                        color: .financial,
                        onNavigate: {
                            onNavigate(.financialGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Things",
                        subtitle: "Meaningful items you want.",
                        color: .goods,
                        onNavigate: {
                            onNavigate(.goodsGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Skills",
                        subtitle: "What you want to learn or improve.",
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

