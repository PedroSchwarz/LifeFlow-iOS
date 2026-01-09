//
//  LifeGoalDetailsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI

struct LifeGoalDetailsScreen: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    let goal: LifeGoal
    let onEdit: () -> Void
    
    private var sortedGoods: [GoodGoal] {
        goal.goods.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var sortedSkills: [SkillGoal] {
        goal.skills.sorted { $0.dueDate < $1.dueDate }
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                LifeGoalDatesHeader(
                    startDate: goal.startDate,
                    endDate: goal.endDate
                )
                
                // MARK: - Place
                if let place = goal.place {
                    HStack(spacing: 20) {
                        GoalTimeline(centered: false, color: .places)
                        PlaceItem(place: place)
                    }
                }
                
                // MARK: - Career Path
                if let career = goal.career {
                    HStack(spacing: 20) {
                        GoalTimeline(centered: false, color: .career)
                        CareerItem(career: career)
                    }
                }
                
                // MARK: - Financial Milestone
                if let financial = goal.financial {
                    HStack(spacing: 20) {
                        GoalTimeline(centered: false, color: .financial)
                        FinancialItem(financial: financial)
                    }
                }
                
                // MARK: - Goods
                if sortedGoods.isEmpty == false {
                    HStack(spacing: 20) {
                        GoalTimeline(centered: false, color: .goods)
                        LazyVStack(spacing: 20) {
                            ForEach(sortedGoods) { good in
                                GoodItem(good: good, collapsed: true)
                            }
                        }
                    }
                }
                
                // MARK: - Skills
                if sortedSkills.isEmpty == false {
                    HStack(spacing: 20) {
                        GoalTimeline(centered: false, color: .skills)
                        LazyVStack(spacing: 20) {
                            ForEach(sortedSkills) { skill in
                                SkillItem(skill: skill, collapsed: true)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem {
                PrivacyButton()
            }
            
            ToolbarSpacer(.fixed)
            
            ToolbarItem {
                Button {
                    onEdit()
                } label: {
                    Image(systemName: "pencil")
                }
            }
        }
        .navigationTitle("Life Goal")
        .navigationSubtitle("Visualize this goal as a major step in life.")
    }
}
