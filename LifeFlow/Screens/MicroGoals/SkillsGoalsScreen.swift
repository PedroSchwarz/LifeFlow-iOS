//
//  SkillsGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData

struct SkillsGoalsScreen: View {
    @Environment(\.modelContext) private var modelContext
    
    @FocusState private var focused: Bool
    
    @Query(sort: \SkillGoal.dueDate, order: .forward) var skills: [SkillGoal]
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    @State private var skill: SkillGoal? = nil
    @State private var saveFeedbackTrigger = 0
    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var expectedOutcome: String = ""
    @State private var dueDate: Date = Date()
    @State private var imageData: Data? = nil
    
    private var sortedSkills: [SkillGoal] {
        if subscriptionService.isPremium { return skills }
        else { return Array(skills.prefix(3)) }
    }
    
    private var hasReachedLimit: Bool {
        if skill != nil { return false }
        if subscriptionService.isPremium { return false }
        else { return skills.count >= 3 }
    }
    
    let onNavigate: (LifeGoal) -> Void
    
    /// Wide windows (iPad, iPhone Duo) show the goals as a grid of cards.
    @State private var isWide = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(.skills.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 50)
                .offset(x: -150, y: -150)
                .ignoresSafeArea(edges: [.top])
            
            ScrollViewReader { scroll in
                List {
                    GoalSubtitle(title: String(localized: ".skills.title", defaultValue: "Keep track of the skills and hobbies you want to grow."))
                    
                    MicroGoalPaywallLink(currentCount: sortedSkills.count, goalName: String(localized: ".skills", defaultValue: "Skills"))
                    
                    if isWide {
                        MicroGoalTimelineGrid(items: sortedSkills, color: .skills) { skill in
                            SkillItem(skill: skill, collapsed: false)
                        } actions: { skill in
                            MicroGoalMenuActions(
                                lifeGoal: skill.lifeGoal,
                                onOpenLifeGoal: onNavigate,
                                onEdit: {
                                    withAnimation {
                                        self.skill = skill
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                },
                                onDelete: {
                                    if let index = sortedSkills.firstIndex(of: skill) {
                                        deleteSkill(set: IndexSet(integer: index))
                                    }
                                }
                            )
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(sortedSkills) { skill in
                            HStack(alignment: .center, spacing: 20) {
                                GoalTimeline(centered: false, color: .skills)
                                SkillItem(skill: skill, collapsed: false)
                            }
                            .swipeActions(edge: .leading) {
                                if let lifeGoal = skill.lifeGoal {
                                    LifeGoalLinkButton {
                                        onNavigate(lifeGoal)
                                    }
                                }
                                
                                EditGoalButton {
                                    withAnimation {
                                        self.skill = skill
                                        scroll.scrollTo("bottom", anchor: .top)
                                    }
                                }
                            }
                        }
                        .onDelete { deleteSkill(set: $0) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    
                    if skill != nil {
                        MicroDivider()
                    }
                    
                    HStack(alignment: .top, spacing: 20) {
                        GoalTimeline(centered: true, color: .skills)
                        
                        VStack(spacing: 16) {
                            HStack {
                                TextField("Name", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.skill != nil {
                                    Button(String(localized: ".cancelEditing", defaultValue: "Cancel Editing"), systemImage: "trash") {
                                        withAnimation {
                                            self.skill = nil
                                        }
                                    }
                                    .labelStyle(.iconOnly)
                                    .buttonStyle(.borderless)
                                    .tint(.red)
                                }
                            }
                            
                            TextField("Expected Outcome", text: $expectedOutcome, axis: .vertical)
                                .textInputAutocapitalization(.sentences)
                                .lineLimit(1...5)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                            
                            TextField("Notes", text: $notes, axis: .vertical)
                                .textInputAutocapitalization(.sentences)
                                .lineLimit(1...5)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .focused($focused)
                            
                            GoalImagePreview(data: imageData, maxHeight: .infinity)
                            
                            GoalImagePicker(data: imageData) { image in
                                self.imageData = image
                            }
                            
                            DatePicker("Target Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button(action: submitSkill) {
                                Label(String(localized: ".save", defaultValue: "Save"), systemImage: "checkmark")
                                    .labelStyle(.iconOnly)
                                    .frame(maxWidth: .infinity)
                            }
                            .sensoryFeedback(.impact(weight: .medium), trigger: saveFeedbackTrigger)
                            .buttonStyle(.glass)
                            .tint(.green)
                            .disabled(name.isEmpty)
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .id("bottom")
                    .disabled(hasReachedLimit)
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
        .onChange(of: skill) { _, value in
            if let skill = value {
                self.name = skill.name
                self.notes = skill.notes
                self.expectedOutcome = skill.expectedOutcome
                self.imageData = skill.image
                self.dueDate = skill.dueDate
            } else {
                resetForm()
            }
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width >= 600
        } action: { isWide in
            self.isWide = isWide
        }
        .navigationTitle("Skills Goals Timeline")
    }
    
    private func submitSkill() {
        saveFeedbackTrigger += 1
        
        if let skill = self.skill {
            updateSkill(skill)
        } else {
            insertSkill()
        }
        saveSkill()
    }
    
    private func insertSkill() {
        withAnimation {
            modelContext.insert(
                SkillGoal(
                    name: name,
                    notes: notes,
                    expectedOutcome: expectedOutcome,
                    image: imageData,
                    dueDate: dueDate
                )
            )
        }
    }
    
    private func updateSkill(_ skill: SkillGoal) {
        withAnimation {
            skill.name = name
            skill.notes = notes
            skill.expectedOutcome = expectedOutcome
            skill.image = imageData
            skill.dueDate = dueDate
        }
    }
    
    private func saveSkill() {
        withAnimation {
            do {
                try modelContext.save()
                
                self.skill = nil
                resetForm()
            } catch {
                print("Error saving SkillGoal: \(error)")
            }
        }
    }
    
    private func deleteSkill(set: IndexSet) {
        withAnimation {
            self.skill = nil
            
            for offset in set {
                do {
                    modelContext.delete(sortedSkills[offset])
                    try modelContext.save()
                } catch {
                    print("Error while deleting skill: \(error)")
                }
            }
        }
    }
    
    private func resetForm() {
        withAnimation {
            self.name = ""
            self.notes = ""
            self.expectedOutcome = ""
            self.dueDate = Date()
            self.imageData = nil
        }
    }
}

#Preview {
    SkillsGoalsScreen { _ in }
}
