//
//  SplashScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 09/01/26.
//

import SwiftUI

struct SplashScreen: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
    
    @State private var isInitialState: Bool = true
    
    /// The shimmer's dim ends are dropped when it does not move, or when more
    /// contrast is asked for: they would leave the name faint for good.
    var colors: [Color] {
        if reduceMotion || contrast == .increased {
            [.black, .black]
        } else {
            [
                .black.opacity(0.4),
                .black,
                .black.opacity(0.4)
            ]
        }
    }
    
    var startPoint: UnitPoint {
        return isInitialState ?
            .init(x: -1, y: 1) :
            .init(x: 1, y: 1)
    }
    
    var endPoint: UnitPoint {
        return isInitialState ?
            .init(x: 0, y: 0) :
            .init(x: 1.3, y: 1.3)
    }
    
    var body: some View {
        VStack {
            Text("LifeFlow")
                .font(.largeTitle)
                .bold()
                .mask {
                    LinearGradient(
                        gradient: .init(
                            colors: colors
                        ),
                        startPoint: startPoint,
                        endPoint: endPoint
                    )
                }
            
            Text("Life Goals Builder")
                .font(.headline.weight(.regular))
                .mask {
                    LinearGradient(
                        gradient: .init(
                            colors: colors
                        ),
                        startPoint: startPoint,
                        endPoint: endPoint
                    )
                }
                .padding(.bottom)
            
            Text("Personal Life Goals Tracker")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .onAppear {
            // The repeating shimmer is skipped when Reduce Motion is enabled.
            guard reduceMotion == false else { return }
            
            withAnimation(.linear(duration: 2.5).delay(0.25).repeatForever(autoreverses: false)) {
                isInitialState = false
            }
        }
    }
}

#Preview {
    SplashScreen()
}
