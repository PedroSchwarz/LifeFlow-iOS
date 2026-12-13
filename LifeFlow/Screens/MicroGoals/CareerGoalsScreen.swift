//
//  CareerGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData

struct CareerGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @FocusState private var focused: Bool
    
    @Query(sort: \CareerGoal.dueDate, order: .forward) var career: [CareerGoal]
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var path: CareerGoal? = nil
    @State private var saveFeedbackTrigger = 0
    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var companyName: String = ""
    @State private var companySize: CompanySize = .startup
    @State private var dueDate: Date = Date()
    @State private var insightsTarget: CareerInsightsTarget? = nil
    
    private var sortedCareer: [CareerGoal] {
        if subscriptionService.isPremium { return career }
        else { return Array(career.prefix(3)) }
    }
    
    private var remainingGoals: [CareerGoal] {
        Array(career.dropFirst(3))
    }
    
    private var showLockedGoals: Bool {
        subscriptionService.isPremium == false && remainingGoals.isEmpty == false
    }
    
    private var hasReachedLimit: Bool {
        if path != nil { return false }
        if subscriptionService.isPremium { return false }
        else { return career.count >= 3 }
    }
    
    let animation: Namespace.ID
    let onNavigate: (LifeGoal) -> Void
    
    /// Wide windows (iPad, iPhone Duo) show the goals as a grid of cards.
    @State private var isWide = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(.career.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 50)
                .offset(x: -150, y: -150)
                .ignoresSafeArea(edges: [.top])
            
            ScrollViewReader { scroll in
                List {
                    GoalSubtitle(title: String(localized: ".career.title", defaultValue: "Design your career path from beginning to success."))
                    
                    MicroGoalPaywallLink(currentCount: sortedCareer.count, goalName: String(localized: ".career", defaultValue: "Career"))
                    
                    if isWide {
                        MicroGoalTimelineGrid(items: sortedCareer, color: .career) { path in
                            VStack(alignment: .leading) {
                                CareerItem(career: path, isLocked: false)
                                    .matchedTransitionSource(id: path.lifeGoal?.id ?? path.id, in: animation)
                            
                                Button {
                                    insightsTarget = CareerInsightsTarget(goal: path)
                                } label: {
                                    Label("Get Insights", systemImage: "sparkles")
                                        .foregroundStyle(.primary)
                                }
                                .buttonStyle(.glass)
                                .disabled(subscriptionService.isPremium == false)
                            }
                        } actions: { path in
                            MicroGoalMenuActions(
                                lifeGoal: path.lifeGoal,
                                onOpenLifeGoal: onNavigate,
                                onEdit: {
                                    withAnimation {
                                        self.path = path
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                },
                                onDelete: {
                                    if let index = sortedCareer.firstIndex(of: path) {
                                        deletePath(set: IndexSet(integer: index))
                                    }
                                }
                            )
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(sortedCareer) { path in
                            HStack(alignment: .center, spacing: 20) {
                                GoalTimeline(centered: false, color: .career)
                                VStack(alignment: .leading) {
                                    CareerItem(career: path, isLocked: false)
                                        .matchedTransitionSource(id: path.lifeGoal?.id ?? path.id, in: animation)
                                    
                                    Button {
                                        insightsTarget = CareerInsightsTarget(goal: path)
                                    } label: {
                                        Label("Get Insights", systemImage: "sparkles")
                                            .foregroundStyle(.primary)
                                    }
                                    .buttonStyle(.glass)
                                    .disabled(subscriptionService.isPremium == false)
                                }
                            }
                            .swipeActions(edge: .leading) {
                                if let lifeGoal = path.lifeGoal {
                                    LifeGoalLinkButton {
                                        onNavigate(lifeGoal)
                                    }
                                }
                                
                                EditGoalButton {
                                    withAnimation {
                                        self.path = path
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                }
                            }
                        }
                        .onDelete { deletePath(set: $0) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    
                    if path != nil {
                        MicroDivider()
                    }
                    
                    HStack(alignment: .top, spacing: 20) {
                        GoalTimeline(centered: true, color: .career)
                        
                        VStack(spacing: 16) {
                            HStack {
                                TextField("Title/Position", text: $title)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.path != nil {
                                    Button(String(localized: ".cancelEditing", defaultValue: "Cancel Editing"), systemImage: "trash") {
                                        withAnimation {
                                            self.path = nil
                                        }
                                    }
                                    .labelStyle(.iconOnly)
                                    .buttonStyle(.borderless)
                                    .tint(.red)
                                }
                            }
                            
                            TextField("Notes", text: $notes, axis: .vertical)
                                .textInputAutocapitalization(.sentences)
                                .lineLimit(1...5)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                            
                            TextField("Company's Name", text: $companyName)
                                .textInputAutocapitalization(.words)
                                .font(.headline)
                                .focused($focused)
                            
                            Picker("Company's Size", selection: $companySize) {
                                ForEach(CompanySize.allCases, id: \.rawValue) {
                                    Text($0.value)
                                        .tag($0)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.secondary)
                            
                            DatePicker("Target Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button(action: submitPath) {
                                Label(String(localized: ".save", defaultValue: "Save"), systemImage: "checkmark")
                                    .labelStyle(.iconOnly)
                                    .frame(maxWidth: .infinity)
                            }
                            .sensoryFeedback(.impact(weight: .medium), trigger: saveFeedbackTrigger)
                            .buttonStyle(.glass)
                            .tint(.green)
                            .disabled(title.isEmpty)
                        }
                        .listRowSeparator(.hidden)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .id("bottom")
                    .disabled(hasReachedLimit)
                    
                    if showLockedGoals {
                        Section {
                            LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 16, alignment: .top), count: 2), spacing: 16) {
                                ForEach(remainingGoals) { path in
                                    CareerItem(career: path, isLocked: true)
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
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack {
                    Spacer()
                    
                    Button {
                        focused.toggle()
                    } label: {
                        Text("Close")
                    }
                }
            }
        }
        .onChange(of: path) { _, value in
            if let path = value {
                self.title = path.title
                self.notes = path.notes
                self.companyName = path.companyName
                self.companySize = path.companySize
                self.dueDate = path.dueDate
            } else {
                resetForm()
            }
        }
        .sheet(item: $insightsTarget) { wrapper in
            CareerInsightsSheet(target: wrapper.goal, priorPaths: priorPaths(before: wrapper.goal))
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width >= 600
        } action: { isWide in
            self.isWide = isWide
        }
        .navigationTitle("Career Path Goals Timeline")
    }

    /// Career paths that come before `target` on the timeline. `career` is already
    /// sorted by `dueDate` via `@Query`, so filtering preserves chronological order.
    private func priorPaths(before target: CareerGoal) -> [CareerGoal] {
        career.filter { $0.id != target.id && $0.dueDate < target.dueDate }
    }
    
    private func submitPath() {
        saveFeedbackTrigger += 1
        
        if let path = self.path {
            updatePath(path)
        } else {
            insertPath()
        }

        savePath()
    }
    
    private func insertPath() {
        withAnimation {
            modelContext.insert(
                CareerGoal(
                    title: title,
                    notes: notes,
                    companyName: companyName,
                    companySize: companySize,
                    dueDate: dueDate
                )
            )
        }
    }
    
    private func updatePath(_ path: CareerGoal) {
        withAnimation {
            path.title = title
            path.notes = notes
            path.companyName = companyName
            path.companySize = companySize
            path.dueDate = dueDate
        }
    }
    
    private func savePath() {
        withAnimation {
            do {
                try modelContext.save()
                
                self.path = nil
                resetForm()
            } catch {
                print("Error saving CareerGoal: \(error)")
            }
        }
    }
    
    private func deletePath(set: IndexSet) {
        withAnimation {
            self.path = nil
            
            for offset in set {
                do {
                    modelContext.delete(sortedCareer[offset])
                    try modelContext.save()
                } catch {
                    print("Error while deleting path: \(error)")
                }
            }
        }
    }
    
    private func resetForm() {
        withAnimation {
            self.title = ""
            self.notes = ""
            self.companyName = ""
            self.companySize = .startup
            self.dueDate = Date()
        }
    }
}

//#Preview {
//    CareerGoalsScreen { _ in }
//}
