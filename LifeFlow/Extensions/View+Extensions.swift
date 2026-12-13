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

extension View {
    /// Presents a tutorial full screen on compact widths, and as a centered
    /// form sheet on regular ones (iPad, unfolded iPhone Duo), where a full
    /// screen cover leaves its few lines of content lost in empty space.
    func tutorialCover<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(TutorialCoverModifier(isPresented: isPresented, cover: content))
    }

    /// One tutorial or promo page: padded, and at most a comfortable width,
    /// centered, on wide windows.
    func tutorialPageLayout() -> some View {
        modifier(TutorialPageLayoutModifier())
    }
}

private struct TutorialPageLayoutModifier: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            // A page is laid out for one screen; at these sizes its text needs to scroll.
            ScrollView {
                page(content)
            }
            .scrollIndicators(.hidden)
            .contentMargins(.bottom, 48, for: .scrollContent)
        } else {
            page(content)
        }
    }

    private func page(_ content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
    }
}

private struct TutorialCoverModifier<Cover: View>: ViewModifier {
    @Binding var isPresented: Bool
    let cover: () -> Cover

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    func body(content: Content) -> some View {
        if horizontalSizeClass == .regular {
            content
                .sheet(isPresented: $isPresented) {
                    cover()
                        .presentationSizing(.form)
                }
        } else {
            content
                .fullScreenCover(isPresented: $isPresented, content: cover)
        }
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
