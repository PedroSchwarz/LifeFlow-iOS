//
//  View+Extensions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 14/02/26.
//

import SwiftUI

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

extension View {
    /// Keeps scrollable content at a comfortable reading width on wide windows
    /// (iPad, unfolded iPhone Duo, Stage Manager) while backgrounds and scrolling
    /// still span the whole window. On compact widths this has no effect.
    func readableScrollContent(maxWidth: CGFloat = 720) -> some View {
        modifier(ReadableScrollContentModifier(maxWidth: maxWidth))
    }
}

private struct ReadableScrollContentModifier: ViewModifier {
    let maxWidth: CGFloat
    
    @State private var containerWidth: CGFloat = 0
    
    private var horizontalMargin: CGFloat {
        max(0, (containerWidth - maxWidth) / 2)
    }
    
    func body(content: Content) -> some View {
        content
            .contentMargins(.horizontal, horizontalMargin, for: .scrollContent)
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                containerWidth = width
            }
    }
}
