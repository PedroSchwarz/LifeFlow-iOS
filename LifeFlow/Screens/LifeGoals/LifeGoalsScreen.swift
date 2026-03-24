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
    case aiSuggestions
}

struct LifeGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.requestReview) var requestReview
    
    @AppStorage("appCycle") private var appCycle: Int = 0
    @AppStorage("showTutorial") private var showTutorial: Bool = true
    @AppStorage("showPremiumTutorial") private var showPremiumTutorial: Bool = true
    
    @Namespace private var animation
    
    @Query private var goals: [LifeGoal]
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var path: NavigationPath = NavigationPath()
    
    @State private var searchQuery: String = ""
    
    @State private var showMicroGoalsSheet: Bool = false
    
    @State private var isScreenVisible: Bool = false
    
    private var canShowPremiumTutorial: Bool {
        isScreenVisible && subscriptionService.isPremium && showTutorial == false
    }
    
    // Random delays for each circle to make them unique
    private let skyDelay = Double.random(in: 0...0.5)
    private let sunsetDelay = Double.random(in: 0...0.5)
    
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
            ZStack(alignment: .topLeading) {
                Circle()
                    .fill(.sky.opacity(0.5))
                    .frame(width: 400, height: 400)
                    .blur(radius: 50)
                    .phaseAnimator([false, true]) { content, phase in
                        content
                            .scaleEffect(phase ? 1.08 : 1.0)
                            .offset(
                                x: phase ? -90 : -100,
                                y: phase ? -90 : -100
                            )
                    } animation: { phase in
                            .easeInOut(duration: 4.0).delay(skyDelay)
                    }
                    .ignoresSafeArea(edges: [.top])
                
                Circle()
                    .fill(.sunset.opacity(0.5))
                    .frame(width: 250, height: 250)
                    .blur(radius: 50)
                    .phaseAnimator([false, true]) { content, phase in
                        content
                            .scaleEffect(phase ? 1.12 : 0.98)
                            .offset(
                                x: phase ? -95 : -105,
                                y: phase ? -95 : -105
                            )
                    } animation: { phase in
                            .easeInOut(duration: 3.5).delay(sunsetDelay)
                    }
                    .ignoresSafeArea(edges: [.top])
                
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
                                .listRowBackground(Color.clear)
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
                                                    path.append(Routes.lifeGoalDetails(goal))
                                                },
                                                onEdit: {
                                                    path.append(Routes.saveLifeGoal(goal))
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
                        path.append(Routes.settings)
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                
                ToolbarItem { PrivacyButton() }
                
                ToolbarSpacer(.fixed)
                
                if subscriptionService.isPremium {
                    ToolbarItem {
                        AIButton {
                            path.append(Routes.aiSuggestions)
                        }
                    }
                    
                    ToolbarSpacer(.fixed)
                }
                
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
                $0.searchable(text: $searchQuery, prompt: "Search by key...")
            }
            .navigationTitle("LifeFlow")
            .navigationSubtitle("Plan. Visualize. Achieve.")
            .sheet(isPresented: $showMicroGoalsSheet) {
                MicroGoalsSheet { path.append($0) }
            }
            .fullScreenCover(isPresented: $showTutorial) {
                TutorialScreen(showActions: true)
                    .interactiveDismissDisabled(true)
            }
            .if(canShowPremiumTutorial) {
                $0
                    .fullScreenCover(isPresented: $showPremiumTutorial) {
                        PremiumTutorialScreen(showActions: true)
                            .interactiveDismissDisabled(true)
                    }
            }
            .navigationDestination(for: Routes.self) { route in
                switch route {
                case .placesGoals:
                    PlacesGoalsScreen(animation: animation) {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .careerGoals:
                    CareerGoalsScreen(animation: animation) {
                        path.append(Routes.lifeGoalDetails($0))
                    }
                case .financialGoals:
                    FinancialGoalsScreen(animation: animation) {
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
                case .aiSuggestions:
                    AISuggestionsScreen()
                }
            }
            .onAppear {
                isScreenVisible = true
                
                if appCycle > 10 { return }
                 
                if appCycle == 10 {
                    requestReview()
                }
                
                appCycle += 1
            }
            .onDisappear {
                isScreenVisible = false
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
