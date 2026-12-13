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
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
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
        
        // Seed the editable selection once, when the view's state is first created.
        // (Doing this in `onAppear` would overwrite in-progress edits whenever the
        // screen reappears.)
        self._placeGoal = State(initialValue: goal?.place)
        self._careerGoal = State(initialValue: goal?.career)
        self._financialGoal = State(initialValue: goal?.financial)
        self._goodsGoals = State(initialValue: goal?.goods ?? [])
        self._skillsGoals = State(initialValue: goal?.skills ?? [])
        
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
        
        if let financialID = goal?.financial?.id {
            self._financial = Query(
                filter: #Predicate<FinancialGoal> { $0.id == financialID || $0.lifeGoal == nil },
                sort: \FinancialGoal.dueDate,
                order: .forward
            )
        }
        
        if let goodsIDs = goal?.goods?.compactMap({ $0.id }) {
            self._goods = Query(
                filter: #Predicate<GoodGoal> { goodsIDs.contains($0.id) || $0.lifeGoal == nil },
                sort: \GoodGoal.dueDate,
                order: .forward
            )
        }
        
        if let skillsIDs = goal?.skills?.compactMap({ $0.id }) {
            self._skills = Query(
                filter: #Predicate<SkillGoal> { skillsIDs.contains($0.id) || $0.lifeGoal == nil },
                sort: \SkillGoal.dueDate,
                order: .forward
            )
        }
    }
    
    @State private var placeGoal: PlaceGoal? = nil
    @State private var isSelectingPlace: Bool = false
    @State private var careerGoal: CareerGoal? = nil
    @State private var isSelectingCareer: Bool = false
    @State private var financialGoal: FinancialGoal? = nil
    @State private var isSelectingFinancial: Bool = false
    @State private var goodsGoals: [GoodGoal] = []
    @State private var isSelectingGoods: Bool = false
    @State private var skillsGoals: [SkillGoal] = []
    @State private var isSelectingSkills: Bool = false
    @State private var saveFeedbackTrigger: Bool = false
    
    private let calendar: Calendar = .current
    
    var isNotPremium: Bool { subscriptionService.isPremium == false }
    
    private var filteredPlaces: [PlaceGoal] {
        let filtered = places.filter { $0 != placeGoal }
        if subscriptionService.isPremium { return filtered }
        else { return Array(filtered.prefix(3)) }
    }
    
    private var isEmptyPlaces: Bool {
        filteredPlaces.isEmpty
    }
    
    private var filteredCareer: [CareerGoal] {
        let filtered = career.filter { $0 != careerGoal }
        if subscriptionService.isPremium { return filtered }
        else { return Array(filtered.prefix(3)) }
    }
    
    private var isEmptyCareer: Bool {
        filteredCareer.isEmpty
    }
    
    private var filteredFinancial: [FinancialGoal] {
        let filtered = financial.filter { $0 != financialGoal }
        if subscriptionService.isPremium { return filtered }
        else { return Array(filtered.prefix(3)) }
    }
    
    private var isEmptyFinancial: Bool {
        filteredFinancial.isEmpty
    }
    
    private var filteredGoods: [GoodGoal] {
        let filtered = goods.filter { goodsGoals.contains($0) == false }
        if subscriptionService.isPremium { return filtered }
        else { return Array(filtered.prefix(3)) }
    }
    
    private var isEmptyGoods: Bool {
        filteredGoods.isEmpty
    }
    
    private var sortedGoods: [GoodGoal] {
        goodsGoals.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var filteredSkills: [SkillGoal] {
        let filtered = skills.filter { skillsGoals.contains($0) == false }
        if subscriptionService.isPremium { return filtered }
        else { return Array(filtered.prefix(3)) }
    }
    
    private var isEmptySkills: Bool {
        filteredSkills.isEmpty
    }
    
    private var sortedSkills: [SkillGoal] {
        skillsGoals.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var startDate: Date {
        return [
            placeGoal?.dueDate,
            careerGoal?.dueDate,
            financialGoal?.dueDate,
            sortedGoods.lazy.map(\.dueDate).max(),
            sortedSkills.lazy.map(\.dueDate).max()
        ].compactMap { $0 }.min() ?? .now
    }
    
    private var endDate: Date {
        return [
            placeGoal?.dueDate,
            careerGoal?.dueDate,
            financialGoal?.dueDate,
            sortedGoods.lazy.map(\.dueDate).max(),
            sortedSkills.lazy.map(\.dueDate).max()
        ].compactMap { $0 }.max() ?? .now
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
            LazyVStack(alignment: .leading, spacing: 20) {
                LifeGoalDatesHeader(
                    startDate: startDate,
                    endDate: endDate
                )
                
                // MARK: - Place
                LifeGoalSection(
                    hasItem: placeGoal != nil,
                    isSelectingItem: isSelectingPlace,
                    onToggleSelection: {
                        withAnimation {
                            isSelectingPlace.toggle()
                        }
                    },
                    title: String(localized: ".place", defaultValue: "Place"),
                    icon: "mountain.2",
                    subtitle: filteredPlaces.isEmpty ?
                        String(localized: ".noPlacesAvailable", defaultValue: "No places available") :
                        String(localized: ".addPlace", defaultValue: "Add the place you want to live or experience"),
                    disabled: filteredPlaces.isEmpty,
                    color: .places,
                    content: {
                        if let place = placeGoal {
                            VStack(alignment: .leading, spacing: 20) {
                                PlaceItem(place: place, isLocked: false)
                                
                                LifeGoalActions(
                                    onDelete: {
                                        withAnimation {
                                            placeGoal = nil
                                        }
                                    },
                                    onToggleSelection: {
                                        withAnimation {
                                            isSelectingPlace.toggle()
                                        }
                                    },
                                    isSelecing: isSelectingPlace,
                                    canSelect: isEmptyPlaces == false
                                )
                            }
                            .transition(.blurReplace)
                        }
                    }
                )
                
                if isSelectingPlace {
                    ForEach(filteredPlaces) { place in
                        Button {
                            withAnimation(.linear) {
                                self.placeGoal = place
                                self.isSelectingPlace = false
                            }
                        } label: {
                            PlaceItem(place: place, isLocked: false)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .transition(.blurReplace)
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
                    title: String(localized: ".careerPath", defaultValue: "Career Path"),
                    icon: "briefcase",
                    subtitle: filteredCareer.isEmpty ?
                        String(localized: ".noCareerPathsAvailable", defaultValue: "No career paths available") :
                        String(localized: ".describeYourCareer", defaultValue: "Define the role you see yourself growing into"),
                    disabled: filteredCareer.isEmpty,
                    color: .career,
                    content: {
                        if let career = careerGoal {
                            VStack(alignment: .leading, spacing: 20) {
                                CareerItem(career: career, isLocked: false)
                                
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
                            .transition(.blurReplace)
                        }
                    }
                )
                
                if isSelectingCareer {
                    ForEach(filteredCareer) { path in
                        Button {
                            withAnimation {
                                self.careerGoal = path
                                self.isSelectingCareer = false
                            }
                        } label: {
                            CareerItem(career: path, isLocked: false)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .transition(.blurReplace)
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
                    title: String(localized: ".financialMilestone", defaultValue: "Financial Milestone"),
                    icon: "chart.bar",
                    subtitle: filteredFinancial.isEmpty ?
                        String(localized: ".noFinancialMilestonesAvailable", defaultValue: "No financial milestones available") :
                        String(localized: ".setFinancialMilestone", defaultValue: "Set a target that represents your progress"),
                    disabled: filteredFinancial.isEmpty,
                    color: .financial,
                    content: {
                        if let financial = financialGoal {
                            VStack(alignment: .leading, spacing: 20) {
                                FinancialItem(financial: financial, isLocked: false)
                                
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
                            .transition(.blurReplace)
                        }
                    }
                )
                
                if isSelectingFinancial {
                    ForEach(filteredFinancial) { milestone in
                        Button {
                            withAnimation {
                                self.financialGoal = milestone
                                self.isSelectingFinancial = false
                            }
                        } label: {
                            FinancialItem(financial: milestone, isLocked: false)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .transition(.blurReplace)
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
                    title: String(localized: ".goods", defaultValue: "Goods"),
                    icon: "building",
                    subtitle: filteredGoods.isEmpty ?
                        String(localized: ".noGoodsAvailable", defaultValue: "No goods available") :
                        String(localized: ".planAssetsToAcquire", defaultValue: "Plan the assets you want to acquire"),
                    disabled: filteredGoods.isEmpty,
                    color: .goods,
                    content: {
                        LazyVStack(alignment: .leading, spacing: 20) {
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
                        }
                        .transition(.blurReplace)
                    }
                )
                .if(isNotPremium) {
                    $0
                        .disabled(true)
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "lock")
                                .foregroundStyle(Color.goods)
                                .padding(8)
                                .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
                        }
                        .opacity(sortedGoods.isEmpty ? 0.5 : 1)
                }
                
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
                    .transition(.blurReplace)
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
                    title: String(localized: ".lifegoal.skills", defaultValue: "Skills"),
                    icon: "brain.head.profile",
                    subtitle: filteredSkills.isEmpty ?
                        String(localized: ".noSkillsAvailable", defaultValue: "No skills available") :
                        String(localized: ".defineSkillsToDevelop", defaultValue: "Define the skills you want to develop"),
                    disabled: filteredSkills.isEmpty,
                    color: .skills,
                    content: {
                        LazyVStack(alignment: .leading, spacing: 20) {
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
                        }
                        .transition(.blurReplace)
                    }
                )
                .if(isNotPremium) {
                    $0
                        .disabled(true)
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "lock")
                                .foregroundStyle(Color.goods)
                                .padding(8)
                                .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
                        }
                        .opacity(sortedSkills.isEmpty ? 0.5 : 1)
                }
                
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
                    .transition(.blurReplace)
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem {
                PrivacyButton()
            }
            
            ToolbarSpacer(.fixed)
            
            ToolbarItem {
                Button(action: submit) {
                    Label("Save", systemImage: "checkmark")
                        .labelStyle(.iconOnly)
                }
                .tint(.green)
                .disabled(isFormValid == false)
            }
        }
        .navigationTitle("Build a Life Goal")
        .navigationSubtitle("Link your micro goals and build a visual plan.")
        .sensoryFeedback(.impact(weight: .heavy), trigger: isSelectingPlace)
        .sensoryFeedback(.impact(weight: .heavy), trigger: isSelectingCareer)
        .sensoryFeedback(.impact(weight: .heavy), trigger: isSelectingFinancial)
        .sensoryFeedback(.impact(weight: .heavy), trigger: isSelectingGoods)
        .sensoryFeedback(.impact(weight: .heavy), trigger: isSelectingSkills)
        .sensoryFeedback(.impact(weight: .medium), trigger: saveFeedbackTrigger)
    }
    
    private func submit() {
        saveFeedbackTrigger.toggle()
        
        if let goal = self.goal {
            updateGoal(goal)
        } else {
            insertGoal()
        }
        saveGoal()
    }
    
    private func insertGoal() {
        modelContext.insert(
            LifeGoal(
                place: placeGoal,
                career: careerGoal,
                financial: financialGoal,
                skills: skillsGoals,
                goods: goodsGoals,
            )
        )
    }
    
    private func updateGoal(_ goal: LifeGoal) {
        goal.place = placeGoal
        goal.career = careerGoal
        goal.financial = financialGoal
        goal.goods = goodsGoals
        goal.skills = skillsGoals
    }
    
    private func saveGoal() {
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error while inserting new LifeGoal: \(error)")
        }
    }
}

#Preview {
    SaveLifeGoalScreen(goal: nil)
}
