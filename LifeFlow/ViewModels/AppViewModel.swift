//
//  AppViewModel.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 09/01/26.
//

import Foundation

enum AppTab: Hashable {
    case lifeGoals
    case microGoals
    case settings
}

@Observable
final class AppViewModel {
    private(set) var isLoading: Bool = false
    private(set) var isAuthenticated: Bool = false
    var selectedTab: AppTab = .lifeGoals
    
    let localAuthService: LocalAuthService
    
    init(localAuthService: LocalAuthService) {
        self.localAuthService = localAuthService
    }
    
    @MainActor
    func authenticate() async {
        isLoading = true
        
        try? await Task.sleep(for: .seconds(1))
        
        #if DEBUG
        if DemoData.skipsAuthentication {
            if let route = DemoData.route {
                if DemoData.microGoalRoutes.contains(route) { selectedTab = .microGoals }
                if route == "settings" { selectedTab = .settings }
            }
            isAuthenticated = true
            isLoading = false
            return
        }
        #endif
        
        do {
            isAuthenticated = try await localAuthService.authenticate()
        } catch {
            isAuthenticated = false
        }
        
        isLoading = false
    }
    
    func goToSettings() {
        selectedTab = .settings
    }
}
