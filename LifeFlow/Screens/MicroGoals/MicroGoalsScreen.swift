//
//  MicroGoalsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/03/26.
//

import SwiftUI

enum MicroGoalsRoutes: Hashable {
    case placesGoals
    case careerGoals
    case financialGoals
    case goodsGoals
    case skillsGoals
    case saveLifeGoal(LifeGoal?)
    case lifeGoalDetails(LifeGoal)
    case aiSuggestions
}

struct MicroGoalsScreen: View {
    @Environment(AppViewModel.self) private var viewModel
    
    @Namespace private var animation
    
    @State private var subscriptionService = SubscriptionsService.shared
    @State private var path = NavigationPath()
    
    @State private var containerWidth: CGFloat = 0
    
    private var isNotPremium: Bool { subscriptionService.isPremium == false }
    
    /// Three categories per row on wide windows (iPad, iPhone Duo,
    /// landscape), two on phones.
    private var columnCount: Int { containerWidth >= 600 ? 3 : 2 }
    
    var body: some View {
        NavigationStack(path: $path) {
            TabViewBackground(readableWidth: 1000) {
                List {
                    if subscriptionService.isPremium == false {
                        Button {
                            viewModel.goToSettings()
                        } label: {
                            HStack {
                                Text("Subscribe for access to more Micro Goals such as Goods and Skills.")
                                    .font(.subheadline)
                                
                                Spacer(minLength: 20)
                                
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                                    .accessibilityHidden(true)
                            }
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    
                    LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 8, alignment: .top), count: columnCount)) {
                        MicroGoalBox(
                            title: String(localized: ".places", defaultValue: "Places"),
                            subtitle: String(localized: ".whereYouWantToGoOrLive", defaultValue: "Where you want to go or live."),
                            color: .places,
                            onNavigate: {
                                path.append(MicroGoalsRoutes.placesGoals)
                            }
                        )
                        
                        MicroGoalBox(
                            title: String(localized: ".career", defaultValue: "Career"),
                            subtitle: String(localized: ".rolesCompaniesAndMilestones", defaultValue: "Roles, companies, and milestones."),
                            color: .career,
                            onNavigate: {
                                path.append(MicroGoalsRoutes.careerGoals)
                            }
                        )
                        
                        MicroGoalBox(
                            title: String(localized: ".finances", defaultValue: "Finances"),
                            subtitle: String(localized: ".incomeSavingsAndInvestments", defaultValue: "Income, savings, and investments."),
                            color: .financial,
                            onNavigate: {
                                path.append(MicroGoalsRoutes.financialGoals)
                            }
                        )
                        
                        MicroGoalBox(
                            title: String(localized: ".goods", defaultValue: "Goods"),
                            subtitle: String(localized: ".meaningfulItemsYouWant", defaultValue: "Meaningful items you want."),
                            color: .goods,
                            onNavigate: {
                                path.append(MicroGoalsRoutes.goodsGoals)
                            }
                        )
                        .if(isNotPremium) {
                            $0
                                .disabled(true)
                                .overlay(alignment: .topTrailing) {
                                    Image(systemName: "lock")
                                        .foregroundStyle(.goods)
                                        .padding(8)
                                        .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
                                }
                        }
                        
                        MicroGoalBox(
                            title: String(localized: "Skills", defaultValue: "Skills"),
                            subtitle: String(localized: ".whatYouWantToLearnOrImprove", defaultValue: "What you want to learn or improve."),
                            color: .skills,
                            onNavigate: {
                                path.append(MicroGoalsRoutes.skillsGoals)
                            }
                        )
                        .if(isNotPremium) {
                            $0
                                .disabled(true)
                                .overlay(alignment: .topTrailing) {
                                    Image(systemName: "lock")
                                        .foregroundStyle(.goods)
                                        .padding(8)
                                        .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
                                }
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
                .listStyle(.plain)
                .toolbar {
                    ToolbarItem {
                        AIButton {
                            path.append(MicroGoalsRoutes.aiSuggestions)
                        }
                        .disabled(subscriptionService.isPremium == false)
                    }
                }
                .navigationDestination(for: MicroGoalsRoutes.self) { route in
                    Group {
                        switch route {
                        case .placesGoals:
                            PlacesGoalsScreen(animation: animation) {
                                path.append(MicroGoalsRoutes.lifeGoalDetails($0))
                            }
                            .readableScrollContent(maxWidth: 1100)
                        case .careerGoals:
                            CareerGoalsScreen(animation: animation) {
                                path.append(MicroGoalsRoutes.lifeGoalDetails($0))
                            }
                            .readableScrollContent(maxWidth: 1100)
                        case .financialGoals:
                            FinancialGoalsScreen(animation: animation) {
                                path.append(MicroGoalsRoutes.lifeGoalDetails($0))
                            }
                            .readableScrollContent(maxWidth: 1100)
                        case .goodsGoals:
                            GoodsGoalsScreen {
                                path.append(MicroGoalsRoutes.lifeGoalDetails($0))
                            }
                            .readableScrollContent(maxWidth: 1100)
                        case .skillsGoals:
                            SkillsGoalsScreen {
                                path.append(MicroGoalsRoutes.lifeGoalDetails($0))
                            }
                            .readableScrollContent(maxWidth: 1100)
                        case .saveLifeGoal(let goal):
                            SaveLifeGoalScreen(goal: goal)
                                .readableScrollContent()
                        case .lifeGoalDetails(let goal):
                            LifeGoalDetailsScreen(
                                goal: goal,
                                onEdit: { path.append(MicroGoalsRoutes.saveLifeGoal(goal)) }
                            )
                            .navigationTransition(.zoom(sourceID: goal.id, in: animation))
                        case .aiSuggestions:
                            AISuggestionsScreen()
                                .readableScrollContent()
                        }
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                containerWidth = width
            }
            #if DEBUG
            .task {
                let routes: [String: MicroGoalsRoutes] = [
                    "places": .placesGoals, "career": .careerGoals, "financial": .financialGoals,
                    "goods": .goodsGoals, "skills": .skillsGoals, "ai": .aiSuggestions
                ]
                if let route = DemoData.route, let destination = routes[route] { path.append(destination) }
            }
            #endif
            .navigationTitle("Micro Goals")
            .navigationSubtitle("Organize your micro goals and link them together over time.")
        }
    }
}

#Preview {
    MicroGoalsScreen()
        .environment(AppViewModel(localAuthService: .init()))
}
