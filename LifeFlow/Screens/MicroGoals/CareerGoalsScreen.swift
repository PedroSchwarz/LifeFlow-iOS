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
    
    @State private var path: CareerGoal? = nil
    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var companyName: String = ""
    @State private var companySize: CompanySize = .startup
    @State private var dueDate: Date = Date()
    
    let onNavigate: (LifeGoal) -> Void
    
    var body: some View {
        ScrollViewReader { scroll in
            List {
                GoalSubtitle(title: "Plan your career path from start to finish.")
                
                ForEach(career) { path in
                    HStack(alignment: .center, spacing: 20) {
                        GoalTimeline(centered: false, color: .career)
                        CareerItem(career: path)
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
                                scroll.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }
                }
                .onDelete { deletePath(set: $0) }
                .listRowSeparator(.hidden)
                
                HStack(alignment: .top, spacing: 20) {
                    GoalTimeline(centered: true, color: .career)
                    
                    VStack(spacing: 20) {
                        VStack {
                            HStack {
                                TextField("Title/Position", text: $title)
                                    .textInputAutocapitalization(.words)
                                    .font(.title2)
                                    .focused($focused)
                                
                                Spacer()
                                
                                if self.path != nil {
                                    Button {
                                        self.path = nil
                                    } label: {
                                        Image(systemName: "trash")
                                    }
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
                                    Text($0.rawValue.capitalized)
                                        .tag($0)
                                }
                            }
                            .padding(.vertical, 8)
                            .pickerStyle(.menu)
                            .tint(.secondary)
                            
                            DatePicker("Until Date", selection: $dueDate, displayedComponents: .date)
                            
                            Button {
                                if let path = self.path {
                                    updatePath(path)
                                } else {
                                    insertPath()
                                }
                                
                                savePath()
                            } label: {
                                Image(systemName: "checkmark")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.glassProminent)
                            .tint(.green)
                            .disabled(title.isEmpty)
                        }
                    }
                    .listRowSeparator(.hidden)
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
        .navigationTitle("Career Path Goals Timeline")
    }
    
    private func insertPath() {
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
    
    private func updatePath(_ path: CareerGoal) {
        path.title = title
        path.notes = notes
        path.companyName = companyName
        path.companySize = companySize
        path.dueDate = dueDate
    }
    
    private func savePath() {
        do {
            try modelContext.save()
            
            self.path = nil
            resetForm()
        } catch {
            print("Error saving CareerGoal: \(error)")
        }
    }
    
    private func deletePath(set: IndexSet) {
        for offset in set {
            do {
                modelContext.delete(career[offset])
                try modelContext.save()
            } catch {
                print("Error while deleting path: \(error)")
            }
        }
    }
    
    private func resetForm() {
        self.title = ""
        self.notes = ""
        self.companyName = ""
        self.companySize = .startup
        self.dueDate = Date()
    }
}

#Preview {
    CareerGoalsScreen { _ in }
}
