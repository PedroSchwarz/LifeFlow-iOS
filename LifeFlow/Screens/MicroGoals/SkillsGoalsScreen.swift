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
    
    @State private var skill: SkillGoal? = nil
    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var expectedOutcome: String = ""
    @State private var dueDate: Date = Date()
    @State private var imageData: Data? = nil
    
    let onNavigate: (LifeGoal) -> Void
    
    var body: some View {
        ScrollViewReader { scroll in
            List {
                GoalSubtitle(title: "Track any skills and/or hobbies that you want to develop.")
                
                ForEach(skills) { skill in
                    HStack(alignment: .center, spacing: 20) {
                        GoalTimeline(centered: false, color: .skills)
                        SkillItem(skill: skill, collapsed: false)
                    }
                    .swipeActions(edge: .leading) {
                        EditGoalButton {
                            withAnimation {
                                self.skill = skill
                                scroll.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                        
                        if let lifeGoal = skill.lifeGoal {
                            LifeGoalLinkButton {
                                onNavigate(lifeGoal)
                            }
                        }
                    }
                }
                .onDelete { deleteSkill(set: $0) }
                .listRowSeparator(.hidden)
                
                HStack(alignment: .top, spacing: 20) {
                    GoalTimeline(centered: true, color: .skills)
                    
                    VStack(spacing: 20) {
                        VStack {
                            HStack {
                                TextField("Skill's Name", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.skill != nil {
                                    Button {
                                        self.skill = nil
                                    } label: {
                                        Image(systemName: "trash")
                                    }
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
                        }
                        
                        GoalImagePreview(data: imageData, maxHeight: .infinity)
                        
                        GoalImagePicker(data: imageData) { image in
                            self.imageData = image
                        }
                        
                        DatePicker("Until Date", selection: $dueDate, displayedComponents: .date)
                        
                        Button {
                            if let skill = self.skill {
                                updateSkill(skill)
                            } else {
                                insertSkill()
                            }
                            saveSkill()
                        } label: {
                            Image(systemName: "checkmark")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.green)
                        .disabled(name.isEmpty)
                    }
                }
                .listRowSeparator(.hidden)
                .id("bottom")
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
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
        .navigationTitle("Skills Goals Timeline")
    }
    
    private func insertSkill() {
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
    
    private func updateSkill(_ skill: SkillGoal) {
        skill.name = name
        skill.notes = notes
        skill.expectedOutcome = expectedOutcome
        skill.image = imageData
        skill.dueDate = dueDate
    }
    
    private func saveSkill() {
        do {
            try modelContext.save()
            
            self.skill = nil
            resetForm()
        } catch {
            print("Error saving SkillGoal: \(error)")
        }
    }
    
    private func deleteSkill(set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(skills[offset])
                try modelContext.save()
            } catch {
                print("Error while deleting skill: \(error)")
            }
        }
    }
    
    private func resetForm() {
        self.name = ""
        self.notes = ""
        self.expectedOutcome = ""
        self.dueDate = Date()
        self.imageData = nil
    }
}

#Preview {
    SkillsGoalsScreen { _ in }
}
