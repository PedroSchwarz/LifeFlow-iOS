//
//  MicroGoalsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/01/26.
//

import SwiftUI

struct MicroGoalsSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    var isNotPremium: Bool { subscriptionService.isPremium == false }
    
    let onNavigate: (Routes) -> Void
    
    var body: some View {
        NavigationStack {
            List {
                if subscriptionService.isPremium == false {
                    NavigationLink(value: Routes.settings) {
                        Text("Subscribe for access to more Micro Goals such as Goods and Skills.")
                            .font(.subheadline)
                    }
                    .listRowSeparator(.hidden)
                }
                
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
                        title: "Goods",
                        subtitle: "Meaningful items you want.",
                        color: .goods,
                        onNavigate: {
                            onNavigate(.goodsGoals)
                            dismiss()
                        }
                    )
                    .if(isNotPremium) {
                        $0
                            .disabled(true)
                            .overlay(alignment: .topTrailing) {
                                Image(systemName: "lock")
                                    .foregroundStyle(.goods)
                                    .padding(8)
                            }
                    }
                    
                    MicroGoalBox(
                        title: "Skills",
                        subtitle: "What you want to learn or improve.",
                        color: .skills,
                        onNavigate: {
                            onNavigate(.skillsGoals)
                            dismiss()
                        }
                    )
                    .if(isNotPremium) {
                        $0
                            .disabled(true)
                            .overlay(alignment: .topTrailing) {
                                Image(systemName: "lock")
                                    .foregroundStyle(.goods)
                                    .padding(8)
                            }
                    }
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
            .navigationSubtitle("Organize your micro goals and link them together over time.")
            .navigationDestination(for: Routes.self) { routes in
                if routes == .settings {
                    SettingsScreen()
                }
            }
        }
    }
}

