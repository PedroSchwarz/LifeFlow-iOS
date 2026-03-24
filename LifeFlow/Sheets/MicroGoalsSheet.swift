//
//  MicroGoalsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/01/26.
//

import SwiftUI

struct MicroGoalsSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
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
                        title: String(localized: ".places", defaultValue: "Places"),
                        subtitle: String(localized: ".whereYouWantToGoOrLive", defaultValue: "Where you want to go or live."),
                        color: .places,
                        onNavigate: {
                            onNavigate(.placesGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: String(localized: ".career", defaultValue: "Career"),
                        subtitle: String(localized: ".rolesCompaniesAndMilestones", defaultValue: "Roles, companies, and milestones."),
                        color: .career,
                        onNavigate: {
                            onNavigate(.careerGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: String(localized: ".finances", defaultValue: "Finances"),
                        subtitle: String(localized: ".incomeSavingsAndInvestments", defaultValue: "Income, savings, and investments."),
                        color: .financial,
                        onNavigate: {
                            onNavigate(.financialGoals)
                            dismiss()
                        }
                    )
                    
                    MicroGoalBox(
                        title: String(localized: ".goods", defaultValue: "Goods"),
                        subtitle: String(localized: ".meaningfulItemsYouWant", defaultValue: "Meaningful items you want."),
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
                        title: String(localized: "Skills", defaultValue: "Skills"),
                        subtitle: String(localized: ".whatYouWantToLearnOrImprove", defaultValue: "What you want to learn or improve."),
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

