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
    @AppStorage("showClearFlowPromo") private var showClearFlowPromo: Bool = true
    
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
        .onAppear { updateAppCycleAndRequestReview() }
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
