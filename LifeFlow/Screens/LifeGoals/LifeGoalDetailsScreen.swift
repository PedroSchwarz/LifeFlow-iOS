//
//  LifeGoalDetailsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI
import SwiftData

struct LifeGoalDetailsScreen: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"

    @Bindable private var subscriptionService = SubscriptionsService.shared

    @Query(sort: \CareerGoal.dueDate, order: .forward) private var allCareer: [CareerGoal]

    @State private var showPlaceMap: Bool = false
    @State private var showMindMap: Bool = false
    @State private var showPlanInsights: Bool = false
    @State private var insightsTarget: CareerInsightsTarget? = nil

    let goal: LifeGoal
    let onEdit: () -> Void
    
    private var sortedGoods: [GoodGoal] {
        goal.notNullGoods.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var sortedSkills: [SkillGoal] {
        goal.notNullSkills.sorted { $0.dueDate < $1.dueDate }
    }
    
    /// Wide windows (iPad, unfolded iPhone Duo) let the header span the
    /// window and lay the micro goals out as cards in a grid.
    @State private var isWide = false
    
    /// The window's leading and trailing safe area. The scroll view ignores
    /// it so the header photo spans the whole display, under the iPhone Duo's
    /// vertical bar too, while the sections below are inset by it by hand.
    @State private var horizontalInsets = EdgeInsets()
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: isWide ? 0 : nil) {
                LifeGoalDetailsHeader(goal: goal, contentInsets: horizontalInsets) {
                    showPlaceMap = true
                }
                
                if isWide {
                    wideSections
                } else {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        LifeGoalDatesHeader(
                            startDate: goal.startDate,
                            endDate: goal.endDate
                        )
                        
                        careerSection
                        financialSection
                        goodsSection
                        skillsSection
                    }
                    .padding()
                    .padding(.leading, horizontalInsets.leading)
                    .padding(.trailing, horizontalInsets.trailing)
                }
            }
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width >= 600
        } action: { isWide in
            self.isWide = isWide
        }
        .ignoresSafeArea(edges: [.top, .horizontal])
        .background {
            Color.clear
                .onGeometryChange(for: EdgeInsets.self) { proxy in
                    proxy.safeAreaInsets
                } action: { insets in
                    horizontalInsets = EdgeInsets(top: 0, leading: insets.leading, bottom: 0, trailing: insets.trailing)
                }
        }
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItem {
                PrivacyButton()
            }
            
            ToolbarSpacer(.fixed)
            
            ToolbarItem {
                Button {
                    showPlanInsights = true
                } label: {
                    Label("Analyze Plan", systemImage: "sparkles")
                        .labelStyle(.iconOnly)
                }
            }

            ToolbarItem {
                Button {
                    showMindMap = true
                } label: {
                    Label("Mind Map View", systemImage: "point.3.connected.trianglepath.dotted")
                        .labelStyle(.iconOnly)
                }
            }
            
            ToolbarSpacer(.fixed)
            
            ToolbarItem {
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                        .labelStyle(.iconOnly)
                }
            }
        }
        .sheet(isPresented: $showPlaceMap) {
            if let place = goal.place {
                PlaceMapSheet(place: place)
            }
        }
        .navigationDestination(isPresented: $showMindMap) {
            LifeGoalMindMapScreen(goal: goal)
        }
        .sheet(item: $insightsTarget) { wrapper in
            let target = wrapper.goal
            let priors = allCareer
                .filter { $0.id != target.id && $0.dueDate < target.dueDate }
                .sorted { $0.dueDate < $1.dueDate }
            CareerInsightsSheet(target: target, priorPaths: priors)
        }
        .sheet(isPresented: $showPlanInsights) {
            LifeGoalInsightsSheet(goal: goal)
        }
    }

    // MARK: - Sections
    
    /// The dates and a count of what the goal brings together, over a grid
    /// of cards, kept to a comfortable width on very wide windows.
    private var wideSections: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .firstTextBaseline) {
                LifeGoalDatesHeader(
                    startDate: goal.startDate,
                    endDate: goal.endDate
                )
                
                Spacer()
                
                Text("\(partsCount) micro goals")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.app.opacity(0.12), in: .capsule)
            }
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), spacing: 20, alignment: .top)], alignment: .leading, spacing: 20) {
                careerSection.detailsCard(color: .career)
                financialSection.detailsCard(color: .financial)
                goodsSection.detailsCard(color: .goods)
                skillsSection.detailsCard(color: .skills)
            }
        }
        .padding(24)
        .frame(maxWidth: 1100)
        .frame(maxWidth: .infinity)
        .padding(.leading, horizontalInsets.leading)
        .padding(.trailing, horizontalInsets.trailing)
    }
    
    /// How many micro goals this Life Goal links.
    private var partsCount: Int {
        [goal.place != nil, goal.career != nil, goal.financial != nil].filter { $0 }.count
            + sortedGoods.count + sortedSkills.count
    }
    
    @ViewBuilder
    private var careerSection: some View {
        if let career = goal.career {
            LifeGoalDetailsSection(
                color: .career,
                title: String(localized: ".yourCareerChapter", defaultValue: "Your career chapter"),
                content: {
                    VStack(alignment: .leading) {
                        CareerItem(career: career, isLocked: false)
                        
                        Button {
                            insightsTarget = CareerInsightsTarget(goal: career)
                        } label: {
                            Label("Get Insights", systemImage: "sparkles")
                                .foregroundStyle(.primary)
                        }
                        .buttonStyle(.glass)
                        .disabled(subscriptionService.isPremium == false)
                    }
                }
            )
        }
    }
    
    @ViewBuilder
    private var financialSection: some View {
        if let financial = goal.financial {
            LifeGoalDetailsSection(
                color: .financial,
                title: String(localized: ".yourFinancialMilestone", defaultValue: "Your financial milestone"),
                content: {
                    FinancialItem(financial: financial, isLocked: false)
                }
            )
        }
    }
    
    @ViewBuilder
    private var goodsSection: some View {
        if sortedGoods.isEmpty == false {
            LifeGoalDetailsSection(
                color: .goods,
                title: String(localized: ".whatYouComeToOwn", defaultValue: "What you come to own"),
                content: {
                    LazyVStack(spacing: 20) {
                        ForEach(sortedGoods) { good in
                            GoodItem(good: good, collapsed: true)
                        }
                    }
                }
            )
        }
    }
    
    @ViewBuilder
    private var skillsSection: some View {
        if sortedSkills.isEmpty == false {
            LifeGoalDetailsSection(
                color: .skills,
                title: String(localized: ".yourGrowthJourney", defaultValue: "Your growth journey"),
                content: {
                    LazyVStack(spacing: 20) {
                        ForEach(sortedSkills) { skill in
                            SkillItem(skill: skill, collapsed: true)
                        }
                    }
                }
            )
        }
    }
}

private extension View {
    /// A section as a card in the wide grid, tinted with its category.
    func detailsCard(color: Color) -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(color.opacity(0.08))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(color.opacity(0.25), lineWidth: 1)
                    }
            }
    }
}
