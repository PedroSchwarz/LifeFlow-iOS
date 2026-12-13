//
//  TabViewBackground.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/03/26.
//

import SwiftUI

struct TabViewBackground<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // Stored in @State so the delays are generated once, not on every parent re-render.
    @State private var skyDelay = Double.random(in: 0...0.5)
    @State private var sunsetDelay = Double.random(in: 0...0.5)
    
    /// How wide scrolling content may grow on wide windows: a reading width
    /// for lists, more for grids that use the space.
    let readableWidth: CGFloat
    let content: Content

    init(readableWidth: CGFloat = 720, @ViewBuilder content: () -> Content) {
        self.readableWidth = readableWidth
        self.content = content()
    }
    
    /// A single phase disables the continuous blob animation when Reduce Motion is on.
    private var phases: [Bool] {
        reduceMotion ? [false] : [false, true]
    }
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(.sky.opacity(0.5))
                .frame(width: 400, height: 400)
                .blur(radius: 50)
                .phaseAnimator(phases) { content, phase in
                    content
                        .scaleEffect(phase ? 1.08 : 1.0)
                        .offset(
                            x: phase ? -90 : -100,
                            y: phase ? -90 : -100
                        )
                } animation: { phase in
                        .easeInOut(duration: 4.0).delay(skyDelay)
                }
                .ignoresSafeArea(edges: [.top])
            
            Circle()
                .fill(.sunset.opacity(0.5))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .phaseAnimator(phases) { content, phase in
                    content
                        .scaleEffect(phase ? 1.12 : 0.98)
                        .offset(
                            x: phase ? -95 : -105,
                            y: phase ? -95 : -105
                        )
                } animation: { phase in
                        .easeInOut(duration: 3.5).delay(sunsetDelay)
                }
                .ignoresSafeArea(edges: [.top])
            
            content
                .readableScrollContent(maxWidth: readableWidth)
        }
    }
}

#Preview {
    TabViewBackground { EmptyView() }
}
