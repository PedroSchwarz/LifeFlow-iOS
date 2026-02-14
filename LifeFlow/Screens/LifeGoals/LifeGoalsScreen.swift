//
//  LifeGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData
import StoreKit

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
    @Environment(\.requestReview) var requestReview
    
    @AppStorage("appCycle") private var appCycle: Int = 0
    
    @Namespace private var animation
    
    @Query private var goals: [LifeGoal]
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    @State private var path: NavigationPath = NavigationPath()
    
    @State private var searchQuery: String = ""
    
    @State private var showMicroGoalsSheet: Bool = false
    
    var sortedGoals: [LifeGoal] {
        let sorted = goals.sorted { $0.startDate < $1.startDate }
        if subscriptionService.isPremium {
            return sorted
        } else {
            return Array(sorted.prefix(3))
        }
    }
    
    var filteredGoals: [LifeGoal] {
        if searchQuery.isEmpty { return sortedGoals }
        
        let lowercasedQuery = searchQuery.lowercased()
        
        return sortedGoals.filter { goal in
            // Check place name (if exists)
            if let place = goal.place, place.name.lowercased().contains(lowercasedQuery) {
                return true
            }
            
            // Check career fields (if exists)
            if let career = goal.career {
                if career.title.lowercased().contains(lowercasedQuery) ||
                    career.companyName.lowercased().contains(lowercasedQuery) {
                    return true
                }
            }
            
            // Check financial fields (if exists) - convert Decimal to string
            if let financial = goal.financial {
                let incomeString = financial.income.description
                let investmentsString = financial.investments.description
                let savingsString = financial.savings.description
                
                if incomeString.lowercased().contains(lowercasedQuery) ||
                    investmentsString.lowercased().contains(lowercasedQuery) ||
                    savingsString.lowercased().contains(lowercasedQuery) {
                    return true
                }
            }
            
            // Check goods (if not empty)
            if goal.goods.contains(where: { $0.name.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            
            // Check skills (if not empty)
            if goal.skills.contains(where: { $0.name.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            
            return false
        }
    }
    
    var hasReachedLimit: Bool {
        if subscriptionService.isPremium { return false }
        else { return sortedGoals.count >= 3 }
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
                        if subscriptionService.isPremium == false {
                            NavigationLink(value: Routes.settings) {
                                VStack(alignment: .leading) {
                                    Text("**\(sortedGoals.count)** out of 3 availables Life Goals Created")
                                        .font(.headline)
                                        .fontWeight(.regular)
                                    
                                    Text("Subscribe for unlimited access to all your Life Goals")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .listRowSeparator(.hidden)
                        }
                        
                        ForEach(filteredGoals) { goal in
                            LifeGoalItem(
                                goal: goal,
                                onPressed: {
                                    path.append(Routes.lifeGoalDetails(goal))
                                },
                                onEdit: {
                                    path.append(Routes.saveLifeGoal(goal))
                                },
                                onToggleComplete: {
                                    toggleCompleteGoal(goal)
                                }
                            )
                            .matchedTransitionSource(id: goal.id, in: animation)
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
                    .disabled(hasReachedLimit)
                }
            }
            .if(subscriptionService.isPremium) {
                $0
                    .searchable(text: $searchQuery, prompt: "Search by key...")
                    .searchToolbarBehavior(.minimize)
            }
            .navigationTitle("LifeFlow")
            .navigationSubtitle("Plan. Visualize. Achieve.")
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
                    .navigationTransition(.zoom(sourceID: goal.id, in: animation))
                case .settings:
                    SettingsScreen()
                }
            }
            .onAppear {
                if appCycle > 5 { return }
                 
                if appCycle == 5 {
                    requestReview()
                }
                
                appCycle += 1
            }
        }
    }
    
    private func toggleCompleteGoal(_ goal: LifeGoal) {
        do {
            goal.completed.toggle()
            try modelContext.save()
        } catch {
            print("Error while toggling completion of life goal: \(error)")
        }
    }
    
    private func deleteGoal(_ set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(filteredGoals[offset])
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
