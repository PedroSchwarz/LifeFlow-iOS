//
//  UnlockAppScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 09/01/26.
//

import SwiftUI

struct UnlockAppScreen: View {
    let onUnlock: () -> Void
    
    @State private var unlockFeedbackTrigger: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Tap the **Unlock App** button to access your data")
                .multilineTextAlignment(.center)
                .tracking(1)
            
            Button {
                unlockFeedbackTrigger.toggle()
                onUnlock()
            } label: {
                Text("Unlock App")
                    .font(.title3)
                    .padding(.horizontal)
            }
            .buttonStyle(.glass)
            .sensoryFeedback(.impact(weight: .medium), trigger: unlockFeedbackTrigger)
        }
        .padding()
    }
}

#Preview {
    UnlockAppScreen { }
}
