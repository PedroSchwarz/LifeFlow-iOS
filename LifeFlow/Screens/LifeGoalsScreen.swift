//
//  LifeGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData

enum Routes: Hashable {
    case placesGoals
    case careerGoals
    case financialGoals
    case goodsGoals
    case skillsGoals
    case saveLifeGoal(LifeGoal?)
}

struct LifeGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \LifeGoal.endDate, order: .forward) private var goals: [LifeGoal]
    
    @State private var path: NavigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $path) {
            List {
                if goals.isEmpty {
                    ContentUnavailableView(
                        "No Life Goals set up yet.",
                        systemImage: "staroflife",
                        description: Text("Create micro goals for your life, then link them together as Life Goals.")
                    )
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(goals) { goal in
                        Button {
                            path.append(Routes.saveLifeGoal(goal))
                        } label: {
                            HStack {
                                Text(goal.startDate, format: .dateTime.month().year())
                                
                                Text("-")
                                
                                Text(goal.endDate, format: .dateTime.month().year())
                            }
                            .font(.title2)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete {
                        for offset in $0 {
                            do {
                                modelContext.delete(goals[offset])
                                try modelContext.save()
                            } catch {
                                print("Error while deleting life goal: \(error)")
                            }
                        }
                    }
                    .listRowSeparator(.hidden)
                }
                
                LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 8, alignment: .top), count: 2)) {
                    MicroGoalBox(
                        title: "Places Goals",
                        subtitle: "Places to visit or life in",
                        color: .places,
                        onNavigate: {
                            path.append(Routes.placesGoals)
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Career Goals",
                        subtitle: "Positions, companies or seniority you want to achieve",
                        color: .career,
                        onNavigate: {
                            path.append(Routes.careerGoals)
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Financial Goals",
                        subtitle: "Investments, saving, and more",
                        color: .financial,
                        onNavigate: {
                            path.append(Routes.financialGoals)
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Goods Goals",
                        subtitle: "Important items you want (cars, houses, etc.",
                        color: .goods,
                        onNavigate: {
                            path.append(Routes.goodsGoals)
                        }
                    )
                    
                    MicroGoalBox(
                        title: "Skills Goals",
                        subtitle: "Skills you want to develop or improve",
                        color: .skills,
                        onNavigate: {
                            path.append(Routes.skillsGoals)
                        }
                    )
                }
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        path.append(Routes.saveLifeGoal(nil))
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationTitle("LifeFlow")
            .navigationSubtitle("Plan, visualize and achieve your goals")
            .navigationDestination(for: Routes.self) { route in
                switch route {
                case .placesGoals:
                    PlacesGoalsScreen()
                case .careerGoals:
                    CareerGoalsScreen()
                case .financialGoals:
                    FinancialGoalsScreen()
                case .goodsGoals:
                    GoodsGoalsScreen()
                case .skillsGoals:
                    SkillsGoalsScreen()
                case .saveLifeGoal(let goal):
                    SaveLifeGoalScreen(goal: goal)
                }
            }
        }
    }
}

#Preview {
    LifeGoalsScreen()
}
