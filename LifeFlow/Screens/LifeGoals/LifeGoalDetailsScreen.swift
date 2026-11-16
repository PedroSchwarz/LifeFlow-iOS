//
//  LifeGoalDetailsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI
import SwiftData

struct LifeGoalDetailsScreen: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"

    @Bindable private var subscriptionService = SubscriptionsService.shared

    @Query(sort: \CareerGoal.dueDate, order: .forward) private var allCareer: [CareerGoal]

    @State private var showPlaceMap: Bool = false
    @State private var showMindMap: Bool = false
    @State private var showPlanInsights: Bool = false
    @State private var insightsTarget: CareerInsightsTarget? = nil

    let goal: LifeGoal
    let onEdit: () -> Void
    
    private var sortedGoods: [GoodGoal] {
        goal.notNullGoods.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var sortedSkills: [SkillGoal] {
        goal.notNullSkills.sorted { $0.dueDate < $1.dueDate }
    }
    
    var body: some View {
        ScrollView {
            LazyVStack {
                LifeGoalDetailsHeader(goal: goal) {
                    showPlaceMap = true
                }
                
                LazyVStack(alignment: .leading, spacing: 20) {
                    LifeGoalDatesHeader(
                        startDate: goal.startDate,
                        endDate: goal.endDate
                    )

                    // MARK: - Career Path
                    if let career = goal.career {
                        LifeGoalDetailsSection(
                            color: .career,
                            title: String(localized: ".yourCareerChapter", defaultValue: "Your career chapter"),
                            content: {
                                VStack(alignment: .leading) {
                                    CareerItem(career: career, isLocked: false)

                                    Button {
                                        insightsTarget = CareerInsightsTarget(goal: career)
                                    } label: {
                                        Label("Get Insights", systemImage: "sparkles")
                                            .foregroundStyle(.primary)
                                    }
                                    .buttonStyle(.glass)
                                    .disabled(subscriptionService.isPremium == false)
                                }
                            }
                        )
                    }
                    
                    // MARK: - Financial Milestone
                    if let financial = goal.financial {
                        LifeGoalDetailsSection(
                            color: .financial,
                            title: String(localized: ".yourFinancialMilestone", defaultValue: "Your financial milestone"),
                            content: {
                                FinancialItem(financial: financial, isLocked: false)
                            }
                        )
                    }
                    
                    // MARK: - Goods
                    if sortedGoods.isEmpty == false {
                        LifeGoalDetailsSection(
                            color: .goods,
                            title: String(localized: ".whatYouComeToOwn", defaultValue: "What you come to own"),
                            content: {
                                LazyVStack(spacing: 20) {
                                    ForEach(sortedGoods) { good in
                                        GoodItem(good: good, collapsed: true)
                                    }
                                }
                            }
                        )
                    }
                    
                    // MARK: - Skills
                    if sortedSkills.isEmpty == false {
                        LifeGoalDetailsSection(
                            color: .skills,
                            title: String(localized: ".yourGrowthJourney", defaultValue: "Your growth journey"),
                            content: {
                                LazyVStack(spacing: 20) {
                                    ForEach(sortedSkills) { skill in
                                        SkillItem(skill: skill, collapsed: true)
                                    }
                                }
                            }
                        )
                    }
                }
                .padding()
            }
        }
        .ignoresSafeArea(edges: .top)
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem {
                PrivacyButton()
            }
            
            ToolbarSpacer(.fixed)
            
            ToolbarItem {
                Button {
                    showPlanInsights = true
                } label: {
                    Label("Analyze Plan", systemImage: "sparkles")
                        .labelStyle(.iconOnly)
                }
            }

            ToolbarItem {
                Button {
                    showMindMap = true
                } label: {
                    Label("Mind Map View", systemImage: "point.3.connected.trianglepath.dotted")
                        .labelStyle(.iconOnly)
                }
            }
            
            ToolbarSpacer(.fixed)
            
            ToolbarItem {
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                        .labelStyle(.iconOnly)
                }
            }
        }
        .sheet(isPresented: $showPlaceMap) {
            if let place = goal.place {
                PlaceMapSheet(place: place)
            }
        }
        .navigationDestination(isPresented: $showMindMap) {
            LifeGoalMindMapScreen(goal: goal)
        }
        .sheet(item: $insightsTarget) { wrapper in
            let target = wrapper.goal
            let priors = allCareer
                .filter { $0.id != target.id && $0.dueDate < target.dueDate }
                .sorted { $0.dueDate < $1.dueDate }
            CareerInsightsSheet(target: target, priorPaths: priors)
        }
        .sheet(isPresented: $showPlanInsights) {
            LifeGoalInsightsSheet(goal: goal)
        }
    }
}
