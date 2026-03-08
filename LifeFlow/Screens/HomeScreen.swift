//
//  HomeScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/03/26.
//

import SwiftUI
import StoreKit
import SwiftData

enum Tab: Hashable {
    case lifeGoals
    case microGoals
    case settings
}

struct HomeScreen: View {
    @Environment(\.requestReview) var requestReview
    
    @Query private var goals: [LifeGoal]
    
    @AppStorage("appCycle") private var appCycle: Int = 0
    @AppStorage("showTutorial") private var showTutorial: Bool = true
    @AppStorage("showPremiumTutorial") private var showPremiumTutorial: Bool = true
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    @State private var currentTab: Tab = .lifeGoals
    @State private var isScreenVisible: Bool = false
    
    private var hasReachedLimit: Bool {
        if subscriptionService.isPremium { return false }
        else { return goals.count >= 3 }
    }
    
    private var canShowPremiumTutorial: Bool {
        isScreenVisible && subscriptionService.isPremium && showTutorial == false
    }
    
    var body: some View {
        TabView(selection: $currentTab) {
            LifeGoalsScreen()
                .tabItem {
                    Label("Life Goals", systemImage: "staroflife")
                }
                .tag(Tab.lifeGoals)
                .tint(.primary)
            
            MicroGoalsScreen()
                .tabItem {
                    Label("Micro Goals", systemImage: "rectangle.3.group")
                }
                .tag(Tab.microGoals)
                .tint(.primary)
            
            SettingsScreen()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(Tab.settings)
                .tint(.primary)
        }
        .tint(.app)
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
