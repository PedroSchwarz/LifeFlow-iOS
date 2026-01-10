//
//  UnlockAppScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 09/01/26.
//

import SwiftUI

struct UnlockAppScreen: View {
    let onUnlock: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Tap the **Unlock App** button to access your data")
                .multilineTextAlignment(.center)
                .monospaced()
            
            Button {
                onUnlock()
            } label: {
                Text("Unlock App")
                    .font(.title3)
                    .padding(.horizontal)
            }
            .buttonStyle(.glassProminent)
        }
        .padding()
    }
}

#Preview {
    UnlockAppScreen { }
}
