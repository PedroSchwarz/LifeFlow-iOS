//
//  HomeScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/03/26.
//

import SwiftUI
import StoreKit
import SwiftData

struct HomeScreen: View {
    @Environment(AppViewModel.self) private var viewModel
    @Environment(\.requestReview) var requestReview
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    
    @Query private var goals: [LifeGoal]
    
    @AppStorage("appCycle") private var appCycle: Int = 0
    @AppStorage("showTutorial") private var showTutorial: Bool = true
    @AppStorage("showPremiumTutorial") private var showPremiumTutorial: Bool = true
    @AppStorage("showClearFlowPromo") private var showClearFlowPromo: Bool = true
    @AppStorage("dueDateReminders") private var dueDateReminders: Bool = true
    @AppStorage("lastReviewRequestVersion") private var lastReviewRequestVersion: String = ""
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    private var hasReachedLimit: Bool {
        if subscriptionService.isPremium { return false }
        else { return goals.count >= 3 }
    }
    
    private var canShowPremiumTutorial: Bool {
        subscriptionService.isPremium && showTutorial == false
    }
    
    private var canShowClearFlowPromo: Bool {
        showTutorial == false && showPremiumTutorial == false
    }
    
    var body: some View {
        @Bindable var viewModel = viewModel
        
        TabView(selection: $viewModel.selectedTab) {
            Tab("Life Goals", systemImage: "staroflife", value: .lifeGoals) {
                LifeGoalsScreen()
            }
            
            Tab("Micro Goals", systemImage: "rectangle.3.group", value: .microGoals) {
                MicroGoalsScreen()
            }
            
            Tab(value: AppTab.settings, role: .search) {
                SettingsScreen()
            } label: {
                Label("Settings", systemImage: "gearshape")
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tabBarMinimizeBehavior(.onScrollDown)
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
        .if(canShowClearFlowPromo) {
            $0
                .fullScreenCover(isPresented: $showClearFlowPromo) {
                    ClearFlowPromoScreen(showActions: true)
                        .interactiveDismissDisabled(true)
                }
        }
        .onAppear { updateAppCycle() }
        // A new Life Goal is a moment of accomplishment — the best time to ask for a rating.
        .onChange(of: goals.count) { oldCount, newCount in
            if newCount > oldCount { requestReviewIfAppropriate() }
        }
        // Keep due-date reminders in sync whenever the app moves between foreground and background.
        .task(id: scenePhase) {
            await GoalRemindersService.shared.sync(
                context: modelContext,
                enabled: dueDateReminders,
                requestPermission: scenePhase == .active
            )
        }
        // Switching tabs after creating goals is a natural, in-context moment to ask for permission.
        .onChange(of: viewModel.selectedTab) {
            Task {
                await GoalRemindersService.shared.sync(
                    context: modelContext,
                    enabled: dueDateReminders,
                    requestPermission: true
                )
            }
        }
    }
    
    private var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
    
    private func updateAppCycle() {
        appCycle += 1
        
        // Fallback for users who keep coming back but haven't created a Life Goal yet.
        if appCycle >= 10 { requestReviewIfAppropriate() }
    }
    
    /// Asks for a rating at most once per app version, after the user has seen some value.
    private func requestReviewIfAppropriate() {
        guard appCycle >= 2, lastReviewRequestVersion != currentVersion else { return }
        lastReviewRequestVersion = currentVersion
        
        Task {
            // Let the save sheet finish dismissing before the system prompt appears.
            try? await Task.sleep(for: .seconds(1.5))
            requestReview()
        }
    }
}

#Preview {
    HomeScreen()
}
