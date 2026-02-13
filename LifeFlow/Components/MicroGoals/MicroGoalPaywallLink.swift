//
//  MicroGoalPaywallLink.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 13/02/26.
//

import SwiftUI

struct MicroGoalPaywallLink: View {
    @State private var subscriptionService = SubscriptionsService.shared
    
    let currentCount: Int
    let goalName: String
    
    var body: some View {
        Group {
            if subscriptionService.isPremium == false {
                NavigationLink(value: Routes.settings) {
                    VStack(alignment: .leading) {
                        Text("**\(currentCount)** out of 3 availables \(goalName) Goals Created so far")
                            .font(.headline)
                            .fontWeight(.regular)
                        
                        Text("Subscribe for unlimited access to all your \(goalName) Goals")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                EmptyView()
            }
        }
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}
//
//#Preview {
//    MicroGoalPaywallLink()
//}
