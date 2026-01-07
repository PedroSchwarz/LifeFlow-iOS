//
//  SaveLifeGoalScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import SwiftData

struct SaveLifeGoalScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    @Query(
        filter: #Predicate<PlaceGoal> { $0.lifeGoal == nil },
        sort: \PlaceGoal.dueDate, order: .forward
    ) var places: [PlaceGoal]
    @Query(
        filter: #Predicate<CareerGoal> { $0.lifeGoal == nil },
        sort: \CareerGoal.dueDate, order: .forward
    ) var career: [CareerGoal]
    @Query(
        filter: #Predicate<FinancialGoal> { $0.lifeGoal == nil },
        sort: \FinancialGoal.dueDate, order: .forward
    ) var financial: [FinancialGoal]
    @Query(
        filter: #Predicate<GoodGoal> { $0.lifeGoal == nil },
        sort: \GoodGoal.dueDate, order: .forward
    ) var goods: [GoodGoal]
    @Query(
        filter: #Predicate<SkillGoal> { $0.lifeGoal == nil },
        sort: \SkillGoal.dueDate, order: .forward
    ) var skills: [SkillGoal]
    
    
    let goal: LifeGoal?
    
    init(goal: LifeGoal?) {
        self.goal = goal
        
        if let placeID = goal?.place?.id {
            self._places = Query(
                filter: #Predicate<PlaceGoal> { $0.id == placeID || $0.lifeGoal == nil },
                sort: \PlaceGoal.dueDate,
                order: .forward
            )
        }
        
        if let careerID = goal?.career?.id {
            self._career = Query(
                filter: #Predicate<CareerGoal> { $0.id == careerID || $0.lifeGoal == nil },
                sort: \CareerGoal.dueDate,
                order: .forward
            )
        }
        
        if let financialID = goal?.career?.id {
            self._financial = Query(
                filter: #Predicate<FinancialGoal> { $0.id == financialID || $0.lifeGoal == nil },
                sort: \FinancialGoal.dueDate,
                order: .forward
            )
        }
        
        if let goodsIDs = goal?.goods.compactMap({ $0.id }) {
            self._goods = Query(
                filter: #Predicate<GoodGoal> { goodsIDs.contains($0.id) || $0.lifeGoal == nil },
                sort: \GoodGoal.dueDate,
                order: .forward
            )
        }
        
        if let skillsIDs = goal?.skills.compactMap({ $0.id }) {
            self._skills = Query(
                filter: #Predicate<SkillGoal> { skillsIDs.contains($0.id) || $0.lifeGoal == nil },
                sort: \SkillGoal.dueDate,
                order: .forward
            )
        }
    }
    
    @State private var placeGoal: PlaceGoal? = nil
    @State private var isSelectingGoal: Bool = false
    @State private var careerGoal: CareerGoal? = nil
    @State private var isSelectingCareer: Bool = false
    @State private var financialGoal: FinancialGoal? = nil
    @State private var isSelectingFinancial: Bool = false
    @State private var goodsGoals: [GoodGoal] = []
    @State private var isSelectingGoods: Bool = false
    @State private var skillsGoals: [SkillGoal] = []
    @State private var isSelectingSkills: Bool = false
    
    private let calendar: Calendar = .current
    
    private var filteredPlaces: [PlaceGoal] {
        places.filter { $0 != placeGoal }
    }
    
    private var isEmptyPlaces: Bool {
        filteredPlaces.isEmpty
    }
    
    private var filteredCareer: [CareerGoal] {
        career.filter { $0 != careerGoal }
    }
    
    private var isEmptyCareer: Bool {
        filteredCareer.isEmpty
    }
    
    private var filteredFinancial: [FinancialGoal] {
        financial.filter { $0 != financialGoal }
    }
    
    private var isEmptyFinancial: Bool {
        filteredFinancial.isEmpty
    }
    
    private var filteredGoods: [GoodGoal] {
        goods.filter { goodsGoals.contains($0) == false }
    }
    
    private var isEmptyGoods: Bool {
        filteredGoods.isEmpty
    }
    
    private var sortedGoods: [GoodGoal] {
        goodsGoals.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var filteredSkills: [SkillGoal] {
        skills.filter { skillsGoals.contains($0) == false }
    }
    
    private var isEmptySkills: Bool {
        filteredSkills.isEmpty
    }
    
    private var sortedSkills: [SkillGoal] {
        skillsGoals.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var startDate: Date? {
        return [
            placeGoal?.dueDate,
            careerGoal?.dueDate,
            financialGoal?.dueDate,
            sortedGoods.lazy.map(\.dueDate).max(),
            sortedSkills.lazy.map(\.dueDate).max()
        ].compactMap { $0 }.min()
    }
    
    private var endDate: Date? {
        return [
            placeGoal?.dueDate,
            careerGoal?.dueDate,
            financialGoal?.dueDate,
            sortedGoods.lazy.map(\.dueDate).max(),
            sortedSkills.lazy.map(\.dueDate).max()
        ].compactMap { $0 }.max()
    }
    
    private var isFormValid: Bool {
        if placeGoal != nil { return true }
        if careerGoal != nil { return true }
        if financialGoal != nil { return true }
        if !goodsGoals.isEmpty { return true }
        if !skillsGoals.isEmpty { return true }
        
        return false
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                if let startDate = self.startDate, let endDate = self.endDate {
                    HStack {
                        Text(startDate, format: .dateTime.day().month().year())
                            .font(.title2)
                        
                        Text(" - ")
                        
                        Text(endDate, format: .dateTime.day().month().year())
                            .font(.title2)
                    }
                    .foregroundStyle(.secondary)
                }
                
                // MARK: - Place
                LifeGoalSection(
                    hasItem: placeGoal != nil,
                    isSelectingItem: isSelectingGoal,
                    onToggleSelection: {
                        withAnimation {
                            isSelectingGoal.toggle()
                        }
                    },
                    title: "Place",
                    subtitle: "No places available",
                    disabled: filteredPlaces.isEmpty,
                    color: .places,
                    content: {
                        if let place = placeGoal {
                            VStack(alignment: .leading, spacing: 20) {
                                PlaceItem(place: place)
                                
                                LifeGoalActions(
                                    onDelete: {
                                        withAnimation {
                                            placeGoal = nil
                                        }
                                    },
                                    onToggleSelection: {
                                        withAnimation {
                                            isSelectingGoal.toggle()
                                        }
                                    },
                                    isSelecing: isSelectingGoal,
                                    canSelect: isEmptyPlaces == false
                                )
                            }
                            .transition(.opacity)
                        }
                    }
                )
                .listRowSeparator(.hidden)
                
                if isSelectingGoal {
                    ForEach(filteredPlaces) { place in
                        Button {
                            withAnimation(.linear) {
                                self.placeGoal = place
                                self.isSelectingGoal = false
                            }
                        } label: {
                            PlaceItem(place: place)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowSeparator(.hidden)
                    .transition(.opacity)
                }
                
                // MARK: - Career Path
                LifeGoalSection(
                    hasItem: careerGoal != nil,
                    isSelectingItem: isSelectingCareer,
                    onToggleSelection: {
                        withAnimation {
                            isSelectingCareer.toggle()
                        }
                    },
                    title: "Career Path",
                    subtitle: "No career paths available",
                    disabled: filteredCareer.isEmpty,
                    color: .career,
                    content: {
                        if let career = careerGoal {
                            VStack(alignment: .leading, spacing: 20) {
                                CareerItem(career: career)
                                
                                LifeGoalActions(
                                    onDelete: {
                                        withAnimation {
                                            careerGoal = nil
                                        }
                                    },
                                    onToggleSelection: {
                                        withAnimation {
                                            isSelectingCareer.toggle()
                                        }
                                    },
                                    isSelecing: isSelectingCareer,
                                    canSelect: isEmptyCareer == false
                                )
                            }
                            .transition(.opacity)
                        }
                    }
                )
                .listRowSeparator(.hidden)
                
                if isSelectingCareer {
                    ForEach(filteredCareer) { path in
                        Button {
                            withAnimation {
                                self.careerGoal = path
                                self.isSelectingCareer = false
                            }
                        } label: {
                            CareerItem(career: path)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowSeparator(.hidden)
                    .transition(.opacity)
                }
                
                // MARK: - Financial Milestone
                LifeGoalSection(
                    hasItem: financialGoal != nil,
                    isSelectingItem: isSelectingFinancial,
                    onToggleSelection: {
                        withAnimation {
                            isSelectingFinancial.toggle()
                        }
                    },
                    title: "Financial Milestone",
                    subtitle: "No financial milestones available",
                    disabled: filteredFinancial.isEmpty,
                    color: .financial,
                    content: {
                        if let financial = financialGoal {
                            VStack(alignment: .leading, spacing: 20) {
                                FinancialItem(financial: financial)
                                
                                LifeGoalActions(
                                    onDelete: {
                                        withAnimation {
                                            financialGoal = nil
                                        }
                                    },
                                    onToggleSelection: {
                                        withAnimation {
                                            isSelectingFinancial.toggle()
                                        }
                                    },
                                    isSelecing: isSelectingFinancial,
                                    canSelect: isEmptyFinancial == false
                                )
                            }
                            .transition(.opacity)
                        }
                    }
                )
                .listRowSeparator(.hidden)
                
                if isSelectingFinancial {
                    ForEach(filteredFinancial) { milestone in
                        Button {
                            withAnimation {
                                self.financialGoal = milestone
                                self.isSelectingFinancial = false
                            }
                        } label: {
                            FinancialItem(financial: milestone)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowSeparator(.hidden)
                    .transition(.opacity)
                }
                
                // MARK: - Goods
                LifeGoalSection(
                    hasItem: goodsGoals.isEmpty == false,
                    isSelectingItem: isSelectingGoods,
                    onToggleSelection: {
                        withAnimation {
                            isSelectingGoods.toggle()
                        }
                    },
                    title: "Goods",
                    subtitle: "No goods available",
                    disabled: filteredGoods.isEmpty,
                    color: .goods,
                    content: {
                        LazyVStack(alignment: .leading) {
                            ForEach(sortedGoods) { good in
                                GoodItem(good: good, collapsed: true)
                                
                                LifeGoalActions(
                                    onDelete: {
                                        withAnimation {
                                            goodsGoals.removeAll { $0 == good }
                                        }
                                    },
                                    onToggleSelection: {
                                        withAnimation {
                                            isSelectingGoods.toggle()
                                        }
                                    },
                                    isSelecing: isSelectingGoods,
                                    canSelect: isEmptyGoods == false && good == sortedGoods.last
                                )
                            }
                            .transition(.opacity)
                        }
                    }
                )
                .listRowSeparator(.hidden)
                
                if isSelectingGoods {
                    ForEach(filteredGoods) { good in
                        Button {
                            withAnimation {
                                goodsGoals.append(good)
                                
                                if isEmptyGoods {
                                    isSelectingGoods = false
                                }
                            }
                        } label: {
                            GoodItem(good: good, collapsed: true)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowSeparator(.hidden)
                    .transition(.opacity)
                }
                
                // MARK: - Skills
                LifeGoalSection(
                    hasItem: skillsGoals.isEmpty == false,
                    isSelectingItem: isSelectingSkills,
                    onToggleSelection: {
                        withAnimation {
                            isSelectingSkills.toggle()
                        }
                    },
                    title: "Skills",
                    subtitle: "No skills available",
                    disabled: filteredSkills.isEmpty,
                    color: .skills,
                    content: {
                        LazyVStack(alignment: .leading) {
                            ForEach(sortedSkills) { skill in
                                SkillItem(skill: skill, collapsed: true)
                                
                                LifeGoalActions(
                                    onDelete: {
                                        withAnimation {
                                            skillsGoals.removeAll { $0 == skill }
                                        }
                                    },
                                    onToggleSelection: {
                                        withAnimation {
                                            isSelectingSkills.toggle()
                                        }
                                    },
                                    isSelecing: isSelectingSkills,
                                    canSelect: isEmptySkills == false && skill == sortedSkills.last
                                )
                            }
                            .transition(.opacity)
                        }
                    }
                )
                .listRowSeparator(.hidden)
                
                if isSelectingSkills {
                    ForEach(filteredSkills) { skill in
                        Button {
                            withAnimation {
                                self.skillsGoals.append(skill)
                                
                                if isEmptySkills {
                                    isSelectingSkills = false
                                }
                            }
                        } label: {
                            SkillItem(skill: skill, collapsed: true)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowSeparator(.hidden)
                    .transition(.opacity)
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    insertGoal()
                    saveGoal()
                    dismiss()
                } label: {
                    Image(systemName: "checkmark")
                }
                .tint(.green)
                .disabled(isFormValid == false)
            }
        }
        .navigationTitle("Build a Life Goal")
        .navigationSubtitle("Link together your micro goals and build a visual plan.")
        .onAppear {
            if let goal = self.goal {
                self.placeGoal = goal.place
                self.careerGoal = goal.career
                self.financialGoal = goal.financial
                self.goodsGoals = goal.goods
                self.skillsGoals = goal.skills
            }
        }
    }
    
    private func insertGoal() {
        modelContext.insert(
            LifeGoal(
                place: placeGoal,
                career: careerGoal,
                financial: financialGoal,
                skills: skillsGoals,
                goods: goodsGoals,
                startDate: startDate ?? .now,
                endDate: endDate ?? .now
            )
        )
    }
    
    private func saveGoal() {
        do {
            try modelContext.save()
        } catch {
            print("Error while inserting new LifeGoal: \(error)")
        }
    }
}

#Preview {
    SaveLifeGoalScreen(goal: nil)
}
