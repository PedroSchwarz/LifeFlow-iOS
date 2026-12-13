//
//  TutorialScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 21/02/26.
//

import SwiftUI

enum TutorialPage {
    case page1
    case page2
    case page3
}

struct TutorialScreen: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("showTutorial") private var showTutorial: Bool = true
    
    @State private var currentPage: TutorialPage = .page1
    
    let showActions: Bool
    
    var body: some View {
        NavigationStack {
            TabView(selection: $currentPage) {
                TutorialPage1()
                    .tag(TutorialPage.page1)
                
                TutorialPage2(isActive: currentPage == .page2)
                    .tag(TutorialPage.page2)
                
                TutorialPage3(isActive: currentPage == .page3, showActions: showActions) {
                    showTutorial = false
                }
                .tag(TutorialPage.page3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle("Welcome to LifeFlow")
            .toolbar {
                if showActions, currentPage != .page3 {
                    Button {
                        showTutorial = false
                    } label: {
                        Text("Skip")
                    }
                } else if showActions == false {
                    Button(role: .close) { dismiss() }
                }
            }
        }
    }
}

#Preview {
    TutorialScreen(showActions: true)
}

struct TutorialPage1: View {
    @State private var animate: Bool = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Button { } label: {
                Image(systemName: "rectangle.3.group")
            }
            .buttonBorderShape(.circle)
            .buttonStyle(.glass)
            .controlSize(.extraLarge)
            .overlay(alignment: .bottomTrailing, content: {
                Image(systemName: "hand.point.up.left")
            })
            .opacity(animate ? 1 : 0)
            .animation(.easeOut(duration: 1).delay(0.25), value: animate)
            .accessibilityHidden(true)
            
            Text("To create a **Life Goal**, start by setting up your **Micro Goals**. Tap the **Micro Goals** button and choose a category — **Place, Career, or Financial**. You can create up to three goals per category.")
                .font(.body)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.5), value: animate)
            
            LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 8, alignment: .top), count: 3)) {
                AIMicroButton(
                    title: String(localized: ".places", defaultValue: "Places"),
                    color: .places,
                    isSelected: animate,
                    onPressed: {  }
                )
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.75), value: animate)
                .accessibilityHidden(true)
                
                AIMicroButton(
                    title: String(localized: ".career", defaultValue: "Career"),
                    color: .career,
                    isSelected: animate,
                    onPressed: { }
                )
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.85), value: animate)
                .accessibilityHidden(true)
                
                AIMicroButton(
                    title: String(localized: ".finances", defaultValue: "Finances"),
                    color: .financial,
                    isSelected: animate,
                    onPressed: {  }
                )
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.95), value: animate)
                .accessibilityHidden(true)
            }
            
            Spacer()
        }
        .tutorialPageLayout()
        .onAppear { animate = true }
    }
}

struct TutorialPage2: View {
    @State private var animate: Bool = false
    
    var isActive: Bool = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Button { } label: {
                Image(systemName: "plus")
            }
            .buttonBorderShape(.circle)
            .buttonStyle(.glass)
            .controlSize(.extraLarge)
            .overlay(alignment: .bottomTrailing, content: {
                Image(systemName: "hand.point.up.left")
            })
            .opacity(animate ? 1 : 0)
            .animation(.easeOut(duration: 1).delay(0.5), value: animate)
            .accessibilityHidden(true)
            
            Text("Once you’ve created your **Micro Goals**, you can link them together to create a **Life Goal**.")
                .font(.body)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(1), value: animate)
            
            Spacer()
        }
        .tutorialPageLayout()
        .onChange(of: isActive) { oldValue, newValue in
            if newValue && animate == false { animate = true }
        }
    }
}

struct TutorialPage3: View {
    @State private var animate: Bool = false
    
    var isActive: Bool = false
    let showActions: Bool
    let onFinish: () -> Void
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            HStack(spacing: 40) {
                Button { } label: {
                    Image(systemName: "pencil")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(.blue)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.5), value: animate)
                .accessibilityHidden(true)
                
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.clear)
                    .frame(width: 200, height: 80)
                    .glassEffect(in: .rect(cornerRadius: 16))
                    .overlay {
                        LinearGradient(
                            colors: [.clear, Color(.systemBackground)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 1).delay(0.5), value: animate)
            }

            
            HStack(spacing: 40) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.clear)
                    .frame(width: 200, height: 80)
                    .glassEffect(in: .rect(cornerRadius: 16))
                    .overlay {
                        LinearGradient(
                            colors: [.clear, Color(.systemBackground)],
                            startPoint: .trailing,
                            endPoint: .leading
                        )
                    }
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 1).delay(0.75), value: animate)
                
                Button { } label: {
                    Image(systemName: "trash")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(.red)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.75), value: animate)
                .accessibilityHidden(true)
            }

            Text("You can swipe on both **Life Goal** and **Micro Goal** cards to reveal actions. Swipe left to **delete** or swipe right to **edit**.")
                .font(.body)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(1), value: animate)
            
            if showActions {
                Spacer()
                
                Button {
                    onFinish()
                } label: {
                    Text("Finish Tutorial")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .buttonStyle(.glass)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(1), value: animate)
            }
            
            Spacer()
        }
        .tutorialPageLayout()
        .onChange(of: isActive) { oldValue, newValue in
            if newValue && animate == false { animate = true }
        }
    }
}
