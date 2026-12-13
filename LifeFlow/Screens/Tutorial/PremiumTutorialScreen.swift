//
//  PremiumTutorialScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 22/02/26.
//

import SwiftUI

enum PremiumTutorialPage {
    case page1
    case page2
    case page3
    case page4
}

struct PremiumTutorialScreen: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("showPremiumTutorial") private var showPremiumTutorial: Bool = true
    
    @State private var currentPage: PremiumTutorialPage = .page1
    
    let showActions: Bool
    
    var body: some View {
        NavigationStack {
            TabView(selection: $currentPage) {
                PremiumTutorialPage1()
                    .tag(PremiumTutorialPage.page1)
                
                PremiumTutorialPage2(isActive: currentPage == .page2)
                    .tag(PremiumTutorialPage.page2)
                
                PremiumTutorialPage3(isActive: currentPage == .page3)
                    .tag(PremiumTutorialPage.page3)
                
                PremiumTutorialPage4(isActive: currentPage == .page4, showActions: showActions) {
                    showPremiumTutorial = false
                }
                .tag(PremiumTutorialPage.page4)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle("Experience Premium")
            .toolbar {
                if showActions, currentPage != .page4 {
                    Button {
                        showPremiumTutorial = false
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
    PremiumTutorialScreen(showActions: false)
}

struct PremiumTutorialPage1: View {
    @State private var animate: Bool = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Button { } label: {
                Image(systemName: "magnifyingglass")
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
            
            Text("Unlock unlimited **Life** and **Micro Goals**, gain access to two new **Micro Goal** categories — **Skills** and **Goods** — and use advanced search features.")
                .font(.body)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.5), value: animate)
            
            LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 8, alignment: .top), count: 2)) {
                AIMicroButton(
                    title: String(localized: ".goods", defaultValue: "Goods"),
                    color: .goods,
                    isSelected: animate,
                    onPressed: {  }
                )
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.75), value: animate)
                .accessibilityHidden(true)
                
                AIMicroButton(
                    title: String(localized: "Skills", defaultValue: "Skills"),
                    color: .skills,
                    isSelected: animate,
                    onPressed: { }
                )
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.85), value: animate)
                .accessibilityHidden(true)
            }
            
            Spacer()
        }
        .tutorialPageLayout()
        .onAppear { animate = true }
    }
}

struct PremiumTutorialPage2: View {
    @State private var animate: Bool = false
    
    var isActive: Bool = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Button { } label: {
                Image(systemName: "sparkles")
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
            
            HStack(spacing: 40) {
                Button { } label: {
                    Image(systemName: "checkmark")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(.green)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.75), value: animate)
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
                    .animation(.easeOut(duration: 1).delay(0.75), value: animate)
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
                    .animation(.easeOut(duration: 1).delay(1), value: animate)
                
                Button { } label: {
                    Image(systemName: "trash")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(.red)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(1), value: animate)
                .accessibilityHidden(true)
            }
            
            Text("Unsure where to start? Let the **AI Assistant** suggest goals for you. Simply describe your idea, choose the goal type, and review the suggestions. Swipe left to **dismiss** or right to **accept**.")
                .font(.body)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(1.25), value: animate)
            
            Spacer()
        }
        .tutorialPageLayout()
        .onChange(of: isActive) { oldValue, newValue in
            if newValue && animate == false { animate = true }
        }
    }
}

struct PremiumTutorialPage3: View {
    @State private var animate: Bool = false
    
    var isActive: Bool = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            HStack(spacing: 40) {
                Button { } label: {
                    Image(systemName: "checkmark")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(.green)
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
                Button { } label: {
                    Image(systemName: "staroflife.fill")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(.app)
                .opacity(animate ? 1 : 0)
                .animation(.easeOut(duration: 1).delay(0.75), value: animate)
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
                    .animation(.easeOut(duration: 1).delay(0.75), value: animate)
            }
            
            Text("Unlock new actions to enhance how you manage your goals. Complete your **Life Goals** to track your progress and achievements. Access your **Life Goals** instantly from the **Micro Goals** screen.")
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

struct PremiumTutorialPage4: View {
    @State private var animate: Bool = false
    
    var isActive: Bool = false
    
    let showActions: Bool
    let onFinish: () -> Void
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Button { } label: {
                Image(systemName: "map")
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
           
            
            Text("Want to plan a trip? From your **Life Goal** screen, tap the Map button to automatically select the most relevant destination based on your goal details, or search for a specific place. Enter your trip duration and desired activities, then tap **Generate Itinerary** to receive a detailed plan ready to share with friends and family.")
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
