//
//  LifeGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData
import StoreKit

enum LifeGoalsRoutes: Hashable {
    case saveLifeGoal(LifeGoal?)
    case lifeGoalDetails(LifeGoal)
    case settings
    case aiSuggestions
}

struct LifeGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @Namespace private var animation
    
    @Query private var goals: [LifeGoal]
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    @State private var path: NavigationPath = NavigationPath()
    
    @State private var searchQuery: String = ""
    
    private var sortedGoals: [LifeGoal] {
        let sorted = goals.sorted { $0.startDate < $1.startDate }
        if subscriptionService.isPremium {
            return sorted
        } else {
            return Array(sorted.prefix(3))
        }
    }
    
    private var remainingGoals: [LifeGoal] {
        let sorted = goals.sorted { $0.startDate < $1.startDate }
        if sorted.count > 3 {
            return Array(sorted[3...sorted.count - 1])
        } else {
            return []
        }
    }
    
    private var showLockedGoals: Bool {
        subscriptionService.isPremium == false && remainingGoals.isEmpty == false
    }
    
    private var filteredGoals: [LifeGoal] {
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
            if goal.notNullGoods.contains(where: { $0.name.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            
            // Check skills (if not empty)
            if goal.notNullSkills.contains(where: { $0.name.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            
            return false
        }
    }
    
    private var hasReachedLimit: Bool {
        if subscriptionService.isPremium { return false }
        else { return sortedGoals.count >= 3 }
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            TabViewBackground {
                Group {
                    if goals.isEmpty {
                        ContentUnavailableView(
                            "No Life Goals set up yet.",
                            systemImage: "staroflife",
                            description: Text("Create micro goals for your life, then link them together as Life Goals.")
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        List {
                            if subscriptionService.isPremium == false {
                                NavigationLink(value: LifeGoalsRoutes.settings) {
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
                                .listRowBackground(Color.clear)
                            }
                            
                            ForEach(filteredGoals) { goal in
                                LifeGoalItem(
                                    goal: goal,
                                    onPressed: {
                                        path.append(LifeGoalsRoutes.lifeGoalDetails(goal))
                                    },
                                    onEdit: {
                                        path.append(LifeGoalsRoutes.saveLifeGoal(goal))
                                    },
                                    onToggleComplete: {
                                        toggleCompleteGoal(goal)
                                    },
                                    isLocked: false
                                )
                            }
                            .onDelete { deleteGoal($0) }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            
                            if showLockedGoals {
                                Section {
                                    LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 16, alignment: .top), count: 2), spacing: 16) {
                                        ForEach(remainingGoals) { goal in
                                            LifeGoalItem(
                                                goal: goal,
                                                onPressed: {
                                                    path.append(LifeGoalsRoutes.lifeGoalDetails(goal))
                                                },
                                                onEdit: {
                                                    path.append(LifeGoalsRoutes.saveLifeGoal(goal))
                                                },
                                                onToggleComplete: {
                                                    toggleCompleteGoal(goal)
                                                },
                                                isLocked: true
                                            )
                                        }
                                    }
                                    .padding(.bottom, 20)
                                } header: {
                                    VStack(alignment: .leading, spacing: 20) {
                                        MicroDivider()
                                        
                                        Text("Extra Goals")
                                            .font(.title)
                                    }
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                            }
                        }
                        .listStyle(.plain)
                        .scrollIndicators(.hidden)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        path.append(LifeGoalsRoutes.settings)
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                
                ToolbarItem { PrivacyButton() }
                
                ToolbarSpacer(.fixed)
                
                ToolbarItemGroup {
                    if subscriptionService.isPremium {
                        AIButton {
                            path.append(LifeGoalsRoutes.aiSuggestions)
                        }
                    }
                    
                    Button {
                        path.append(LifeGoalsRoutes.saveLifeGoal(nil))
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
            .navigationDestination(for: LifeGoalsRoutes.self) { route in
                switch route {
                case .saveLifeGoal(let goal):
                    SaveLifeGoalScreen(goal: goal)
                case .lifeGoalDetails(let goal):
                    LifeGoalDetailsScreen(
                        goal: goal,
                        onEdit: { path.append(LifeGoalsRoutes.saveLifeGoal(goal)) }
                    )
                    .navigationTransition(.zoom(sourceID: goal.id, in: animation))
                case .settings:
                    SettingsScreen()
                case .aiSuggestions:
                    AISuggestionsScreen()
                }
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
