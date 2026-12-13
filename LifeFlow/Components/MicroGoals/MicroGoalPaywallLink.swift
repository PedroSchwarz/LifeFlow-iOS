//
//  MicroGoalPaywallLink.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 13/02/26.
//

import SwiftUI

struct MicroGoalPaywallLink: View {
    @Environment(AppViewModel.self) private var viewModel
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    let currentCount: Int
    let goalName: String
    
    var body: some View {
        Group {
            if subscriptionService.isPremium == false {
                Button {
                    viewModel.goToSettings()
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("**\(currentCount)** out of 3 availables \(goalName) Goals created")
                                .font(.headline)
                                .fontWeight(.regular)
                            
                            Text("Subscribe for unlimited access to all your goals")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer(minLength: 20)
                        
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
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
