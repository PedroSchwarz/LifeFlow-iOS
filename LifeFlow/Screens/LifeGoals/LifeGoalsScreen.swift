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
    case lifeGoalDetails(LifeGoal)
    case settings
}

struct LifeGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query private var goals: [LifeGoal]
    
    @State private var path: NavigationPath = NavigationPath()
    
    @State private var showMicroGoalsSheet: Bool = false
    
    var sortedGoals: [LifeGoal] {
        goals.sorted { $0.startDate < $1.startDate }
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if goals.isEmpty {
                    ContentUnavailableView(
                        "No Life Goals set up yet.",
                        systemImage: "staroflife",
                        description: Text("Create micro goals for your life, then link them together as Life Goals.")
                    )
                    .listRowSeparator(.hidden)
                } else {
                    List {
                        ForEach(sortedGoals) { goal in
                            LifeGoalItem(
                                goal: goal,
                                onPressed: {
                                    path.append(Routes.lifeGoalDetails(goal))
                                },
                                onEdit: {
                                    path.append(Routes.saveLifeGoal(goal))
                                },
                                onToggleComplete: {
                                    goal.completed.toggle()
                                }
                            )
                        }
                        .onDelete { deleteGoal($0) }
                        .listRowSeparator(.hidden)
                        .listRowSpacing(0)
                    }
                    .listStyle(.plain)
                    .scrollIndicators(.hidden)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        path.append(Routes.settings)
                    } label: {
                        Image(systemName: "person")
                    }
                }
                
                ToolbarItem { PrivacyButton() }
                
                ToolbarSpacer(.fixed)
                
                ToolbarItemGroup {
                    Button {
                        showMicroGoalsSheet = true
                    } label: {
                        Image(systemName: "rectangle.3.group")
                    }
                
                    Button {
                        path.append(Routes.saveLifeGoal(nil))
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationTitle("LifeFlow")
            .navigationSubtitle("Plan, visualize and achieve your goals")
            .sheet(isPresented: $showMicroGoalsSheet) {
                MicroGoalsSheet { path.append($0) }
            }
            .navigationDestination(for: Routes.self) { route in
                switch route {
                case .placesGoals:
                    PlacesGoalsScreen {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .careerGoals:
                    CareerGoalsScreen {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .financialGoals:
                    FinancialGoalsScreen {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .goodsGoals:
                    GoodsGoalsScreen {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .skillsGoals:
                    SkillsGoalsScreen {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .saveLifeGoal(let goal):
                    SaveLifeGoalScreen(goal: goal)
                case .lifeGoalDetails(let goal):
                    LifeGoalDetailsScreen(
                        goal: goal,
                        onEdit: { path.append(Routes.saveLifeGoal(goal)) }
                    )
                case .settings:
                    SettingsScreen()
                }
            }
        }
    }
    
    private func deleteGoal(_ set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(goals[offset])
                try modelContext.save()
            } catch {
                print("Error while deleting life goal: \(error)")
            }
        }
    }
}

#Preview {
    LifeGoalsScreen()
}
