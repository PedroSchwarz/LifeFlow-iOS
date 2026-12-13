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
        var modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )
        
        #if DEBUG
        // Screenshot mode: keep sample data in memory so it never reaches iCloud.
        if DemoData.isEnabled {
            modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        }
        #endif

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Enable automatic merging of external changes
            container.mainContext.autosaveEnabled = true
            
            #if DEBUG
            if DemoData.isEnabled {
                DemoData.seed(into: container.mainContext)
            }
            #endif
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            // Launch with `-StoreShot 1` (to 6) to show an App Store page, or
            // `-StoreExport YES` to write them all as PNGs.
            if StoreExport.isRequested {
                StoreExportScreen()
            } else if let page = StorePage.launched {
                StorePageScreen(page: page)
            } else {
                app
            }
            #else
            app
            #endif
        }
        .modelContainer(sharedModelContainer)
    }

    private var app: some View {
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
}
