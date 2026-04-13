//
//  LifeFlowApp.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import SwiftUI
import SwiftData

@main
struct LifeFlowApp: App {
    @State private var viewModel: AppViewModel = AppViewModel(localAuthService: .init())
    @State private var subscriptionsService: SubscriptionsService = .shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            CareerGoal.self,
            FinancialGoal.self,
            GoodGoal.self,
            PlaceGoal.self,
            SkillGoal.self,
            LifeGoal.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Enable automatic merging of external changes
            container.mainContext.autosaveEnabled = true
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                if viewModel.isLoading {
                    SplashScreen()
                } else if viewModel.isAuthenticated {
                    HomeScreen()
                        .environment(viewModel)
                } else {
                    UnlockAppScreen {
                        Task {
                            await viewModel.authenticate()
                        }
                    }
                }
            }
            .task {
                await viewModel.authenticate()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
