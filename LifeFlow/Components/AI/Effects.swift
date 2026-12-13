/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A structure for creating custom visual effects with SwiftUI.
*/

import SwiftUI

struct BlurredBackgroundModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    func body(content: Content) -> some View {
        content
            .padding(.top, 16)
            .background {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .mask {
                        LinearGradient(colors: [.clear, .white, .white], startPoint: .top, endPoint: .bottom)
                    }
                    .overlay {
                        LinearGradient(colors: [
                            overlayColor.opacity(0),
                            overlayColor.opacity(0.6)
                        ], startPoint: .top, endPoint: .bottom)
                    }
            }
    }
    
    var overlayColor: Color {
        if colorScheme == .light {
            return .white
        } else {
            #if os(macOS)
            return Color(nsColor: .windowBackgroundColor)
            #else
            return Color(uiColor: .systemBackground)
            #endif
        }
    }
}

struct ActivityIcon: View {
    let symbolName: String?
    @ScaledMetric var iconSize: CGFloat = 32
    
    var body: some View {
        if let symbolName {
            Image(systemName: symbolName)
                .foregroundStyle(.primary)
                .frame(minWidth: iconSize, minHeight: iconSize)
                .background {
                    Circle()
                        .stroke(style: .init(lineWidth: 1))
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [.places, .sky, .app, .financial]),
                                center: .init(x: 0.3, y: 0.3),
                                startRadius: 0,
                                endRadius: 32
                            )
                        )
                }
                .transition(.scale)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    func blurredBackground() -> some View {
        modifier(BlurredBackgroundModifier())
    }
}
