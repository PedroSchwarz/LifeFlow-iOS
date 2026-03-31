//
//  LifeGoalLinkButton.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalLinkButton: View {
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    let onPressed: () -> Void
    
    var body: some View {
        Button {
            onPressed()
        } label: {
            Image(systemName: "staroflife")
        }
        .tint(subscriptionService.isPremium ? .app : .gray)
        .disabled(subscriptionService.isPremium == false)
    }
}

#Preview {
    LifeGoalLinkButton { }
}
