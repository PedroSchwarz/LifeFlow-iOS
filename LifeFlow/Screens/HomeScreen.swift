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
    
    @Query private var goals: [LifeGoal]
    
    @AppStorage("appCycle") private var appCycle: Int = 0
    @AppStorage("showTutorial") private var showTutorial: Bool = true
    @AppStorage("showPremiumTutorial") private var showPremiumTutorial: Bool = true
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    @State private var isScreenVisible: Bool = false
    
    private var hasReachedLimit: Bool {
        if subscriptionService.isPremium { return false }
        else { return goals.count >= 3 }
    }
    
    private var canShowPremiumTutorial: Bool {
        isScreenVisible && subscriptionService.isPremium && showTutorial == false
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
        .onAppear {
            isScreenVisible = true
            updateAppCycleAndRequestReview()
        }
        .onDisappear {
            isScreenVisible = false
        }
    }
    
    private func updateAppCycleAndRequestReview() {
        if appCycle > 10 { return }
        
        if appCycle == 10 {
            requestReview()
        }
        
        appCycle += 1
    }
}

#Preview {
    HomeScreen()
}
