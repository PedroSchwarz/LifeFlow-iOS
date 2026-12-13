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
}

struct LifeGoalsScreen: View {
    @Environment(AppViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    
    @Namespace private var animation
    
    @Query private var goals: [LifeGoal]
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var path: NavigationPath = NavigationPath()
    
    @State private var searchQuery: String = ""
    
    @State private var showMindMap: Bool = false
    
    @State private var containerWidth: CGFloat = 0
    
    /// A grid card's height follows the text size, so larger text is not clipped.
    @ScaledMetric private var gridCardHeight: CGFloat = 236
    
    /// Wide windows (iPad, iPhone Duo, landscape) lay the goals out as a grid
    /// of cards instead of a single narrow column.
    private var usesGrid: Bool { containerWidth >= 600 }
    
    /// Goals sorted by their derived `startDate`. `startDate` is computed from the
    /// children's due dates, so it can't be used as a `@Query` sort descriptor.
    private var goalsByStartDate: [LifeGoal] {
        goals.sorted { $0.startDate < $1.startDate }
    }
    
    private var upcomingGoal: LifeGoal? {
        goals
            .filter { $0.completed == false }
            .min { $0.startDate < $1.startDate }
    }
    
    private var sortedGoals: [LifeGoal] {
        let sorted = goalsByStartDate
        if subscriptionService.isPremium {
            return sorted
        } else {
            return Array(sorted.prefix(3))
        }
    }
    
    private var remainingGoals: [LifeGoal] {
        Array(goalsByStartDate.dropFirst(3))
    }
    
    private var showLockedGoals: Bool {
        subscriptionService.isPremium == false && goals.count > 3
    }
    
    private var filteredGoals: [LifeGoal] {
        if searchQuery.isEmpty { return sortedGoals }
        
        return sortedGoals.filter { goal in
            // Check place name (if exists)
            if let place = goal.place, place.name.localizedStandardContains(searchQuery) {
                return true
            }
            
            // Check career fields (if exists)
            if let career = goal.career {
                if career.title.localizedStandardContains(searchQuery) ||
                    career.companyName.localizedStandardContains(searchQuery) {
                    return true
                }
            }
            
            // Check financial fields (if exists) - convert Decimal to string
            if let financial = goal.financial {
                if financial.income.description.localizedStandardContains(searchQuery) ||
                    financial.investments.description.localizedStandardContains(searchQuery) ||
                    financial.savings.description.localizedStandardContains(searchQuery) {
                    return true
                }
            }
            
            // Check goods (if not empty)
            if goal.notNullGoods.contains(where: { $0.name.localizedStandardContains(searchQuery) }) {
                return true
            }
            
            // Check skills (if not empty)
            if goal.notNullSkills.contains(where: { $0.name.localizedStandardContains(searchQuery) }) {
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
            TabViewBackground(readableWidth: usesGrid ? 1400 : 720) {
                Group {
                    if goals.isEmpty {
                        ContentUnavailableView(
                            "No Life Goals set up yet.",
                            systemImage: "staroflife",
                            description: Text("Create micro goals for your life, then link them together as Life Goals.")
                        )
                    } else if usesGrid {
                        goalsGrid
                    } else {
                        goalsList
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                containerWidth = width
            }
            .toolbar {
                ToolbarItem {
                    PrivacyButton()
                }
                
                ToolbarSpacer(.fixed)
                
                ToolbarItemGroup {
                    
                    if upcomingGoal != nil {
                        Button {
                            showMindMap = true
                        } label: {
                            Label("Mind Map View", systemImage: "point.3.connected.trianglepath.dotted")
                                .labelStyle(.iconOnly)
                        }
                    }
                    
                    Button {
                        path.append(LifeGoalsRoutes.saveLifeGoal(nil))
                    } label: {
                        Label("Add Life Goal", systemImage: "plus")
                            .labelStyle(.iconOnly)
                    }
                    .disabled(hasReachedLimit)
                }
            }
            .if(subscriptionService.isPremium) {
                $0
                    .searchable(text: $searchQuery, prompt: "Search by key...")
                    .searchToolbarBehavior(.minimize)
            }
            #if DEBUG
            .task {
                switch DemoData.route {
                case "mindmap": showMindMap = true
                case "details": if let first = sortedGoals.first { path.append(LifeGoalsRoutes.lifeGoalDetails(first)) }
                default: break
                }
            }
            #endif
            .navigationTitle("Life Goals")
            .navigationSubtitle("Plan. Visualize. Achieve.")
            .navigationDestination(for: LifeGoalsRoutes.self) { route in
                Group {
                    switch route {
                    case .saveLifeGoal(let goal):
                        SaveLifeGoalScreen(goal: goal)
                            .readableScrollContent()
                    case .lifeGoalDetails(let goal):
                        LifeGoalDetailsScreen(
                            goal: goal,
                            onEdit: { path.append(LifeGoalsRoutes.saveLifeGoal(goal)) }
                        )
                        .navigationTransition(.zoom(sourceID: goal.id, in: animation))
                    }
                }
            }
            .navigationDestination(isPresented: $showMindMap) {
                if let upcomingGoal {
                    LifeGoalsMindMapScreen(goals: goals, centerGoal: upcomingGoal)
                }
            }
        }
    }
    
    

    // MARK: - Layouts
    
    private var premiumBanner: some View {
        Button {
            viewModel.goToSettings()
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text("**\(sortedGoals.count)** out of 3 availables Life Goals Created")
                        .font(.headline)
                        .fontWeight(.regular)
                    
                    Text("Subscribe for unlimited access to all your Life Goals")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer(minLength: 20)
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    /// One column of cards along a timeline, with swipe actions.
    private var goalsList: some View {
        List {
            if subscriptionService.isPremium == false {
                premiumBanner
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
    
    /// Cards side by side, as many columns as fit. Swipe actions only work in
    /// a list, so a context menu offers the same actions here.
    private var goalsGrid: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if subscriptionService.isPremium == false {
                    premiumBanner
                }
                
                LazyVGrid(columns: gridColumns, spacing: 24) {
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
                            isLocked: false,
                            timeline: .top
                        )
                        .frame(height: gridCardHeight)
                        .contextMenu { gridActions(for: goal) }
                    }
                }
                
                if showLockedGoals {
                    VStack(alignment: .leading, spacing: 20) {
                        MicroDivider()
                        
                        Text("Extra Goals")
                            .font(.title)
                            .accessibilityAddTraits(.isHeader)
                        
                        LazyVGrid(columns: gridColumns, spacing: 16) {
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
                    }
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
    }
    
    private var gridColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 280), spacing: 16, alignment: .top)]
    }
    
    @ViewBuilder
    private func gridActions(for goal: LifeGoal) -> some View {
        Button {
            toggleCompleteGoal(goal)
        } label: {
            Label(
                goal.completed
                    ? String(localized: ".markAsIncomplete", defaultValue: "Mark as Incomplete")
                    : String(localized: ".markAsComplete", defaultValue: "Mark as Complete"),
                systemImage: goal.completed ? "arrow.uturn.backward" : "checkmark"
            )
        }
        .disabled(subscriptionService.isPremium == false)
        
        Button {
            path.append(LifeGoalsRoutes.saveLifeGoal(goal))
        } label: {
            Label(String(localized: ".edit", defaultValue: "Edit"), systemImage: "pencil")
        }
        
        Button(role: .destructive) {
            deleteGoals([goal])
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
    
    // MARK: - Toogle Complete Goal
    
    private func toggleCompleteGoal(_ goal: LifeGoal) {
        do {
            goal.completed.toggle()
            try modelContext.save()
        } catch {
            print("Error while toggling completion of life goal: \(error)")
        }
    }
    
    // MARK: - Delete Goal
    
    private func deleteGoal(_ set: IndexSet) {
        // Resolve the goals up front so the offsets are applied to a stable snapshot
        // rather than re-evaluating `filteredGoals` after each deletion.
        deleteGoals(set.map { filteredGoals[$0] })
    }
    
    private func deleteGoals(_ goalsToDelete: [LifeGoal]) {
        for goal in goalsToDelete {
            modelContext.delete(goal)
        }
        do {
            try modelContext.save()
        } catch {
            print("Error while deleting life goal: \(error)")
        }
    }
}

#Preview {
    LifeGoalsScreen()
}
