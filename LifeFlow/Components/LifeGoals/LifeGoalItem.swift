//
//  LifeGoalItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI

struct LifeGoalItem: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorSchemeContrast) private var contrast
    
    /// The card's height cap follows the text size, so larger text is not clipped.
    @ScaledMetric private var cardMaxHeight: CGFloat = 300
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    let goal: LifeGoal
    let onPressed: () -> Void
    let onEdit: () -> Void
    let onToggleComplete: () -> Void
    let isLocked: Bool
    /// Where the timeline goes: beside the card in the list, or across its
    /// top, with the goal's progress, in the grid on wide windows.
    var timeline: TimelinePlacement = .leading
    
    enum TimelinePlacement {
        case leading, top
    }
    
    /// How far along the goal is, from when it was set up to its last
    /// target date.
    private var progress: Double {
        if goal.completed { return 1 }
        let total = goal.endDate.timeIntervalSince(goal.createdAt)
        guard total > 0 else { return 0 }
        return Date.now.timeIntervalSince(goal.createdAt) / total
    }
    
    // Generate random delay once per item (@State keeps it stable across parent re-renders)
    @State private var animationDelay = Double.random(in: 0.1...1.1)
    @State private var animationDuration = Double.random(in: 10...20)
    
    var body: some View {
        Button {
            onPressed()
        } label: {
            if timeline == .top && isLocked == false {
                VStack(alignment: .leading, spacing: 12) {
                    TimelineTrack(color: .app, progress: progress, completed: goal.completed)
                    card
                }
                .contentShape(.rect)
            } else {
                HStack(spacing: 20) {
                    if isLocked == false {
                        VStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.green.opacity(0.5))
                                .frame(maxWidth: 2, maxHeight: goal.completed ? .infinity : 0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: goal.completed)
                        
                            Circle()
                                .fill(goal.completed ? .green : .clear)
                                .overlay {
                                    Circle()
                                        .stroke(.app, lineWidth: 2)
                                        .opacity(goal.completed ? 0 : 1)
                                }
                                .frame(width: 10, height: 10)
                                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: goal.completed)
                        
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.app.opacity(0.5))
                                .frame(maxWidth: 2, maxHeight: goal.completed ? 0 : .infinity)
                                .animation(.easeInOut(duration: 0.4), value: goal.completed)
                        }
                    }
                
                    card
                }
                .contentShape(.rect)
            }
        }
        .buttonStyle(.plain)
        .accessibilityValue(accessibilityStatus)
        .if(isLocked == false) {
            $0.swipeActions(edge: .leading) {
                Button {
                    onToggleComplete()
                } label: {
                    Label(
                        goal.completed
                            ? String(localized: ".markAsIncomplete", defaultValue: "Mark as Incomplete")
                            : String(localized: ".markAsComplete", defaultValue: "Mark as Complete"),
                        systemImage: goal.completed ? "arrow.uturn.backward" : "checkmark"
                    )
                    .labelStyle(.iconOnly)
                    .contentTransition(.symbolEffect(.replace))
                }
                .tint(subscriptionService.isPremium == false ? .gray : (goal.completed ? .orange : .green))
                .disabled(subscriptionService.isPremium == false)
                
                Button {
                    onEdit()
                } label: {
                    Label(String(localized: ".edit", defaultValue: "Edit"), systemImage: "pencil")
                        .labelStyle(.iconOnly)
                }
                .tint(.blue)
            }
        }
        .sensoryFeedback(.success, trigger: goal.completed, condition: { oldValue, newValue in
            oldValue == false && newValue
        })
        .disabled(isLocked)
        .overlay(alignment: .topTrailing, content: {
            if isLocked == false {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.goods)
                    .scaleEffect(goal.completed ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.3).delay(0.7), value: goal.completed)
                    .padding()
                    .accessibilityHidden(true)
            } else {
                Image(systemName: "lock")
                    .foregroundStyle(.goods)
                    .padding(8)
                    .accessibilityHidden(true)
            }
        })
        .colorScheme(.dark)
    }
    
    /// The seal and the lock are images over the card; VoiceOver hears them as the button's value.
    private var accessibilityStatus: String {
        if isLocked {
            String(localized: ".locked", defaultValue: "Locked")
        } else if goal.completed {
            String(localized: ".completed", defaultValue: "Completed")
        } else {
            ""
        }
    }
    
    private var card: some View {
        VStack(alignment: .leading) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    // One wrapping text: four words side by side on one line get too small to read.
                    Text("From **\(goal.startDate, format: .dateTime.month(.abbreviated).year())** to **\(goal.endDate, format: .dateTime.month(.abbreviated).year())**")
                } else {
                    HStack(spacing: 4) {
                        Text("From")
                        Text(goal.startDate, format: .dateTime.month(.abbreviated).year())
                            .bold()
                        Text("to")
                        Text(goal.endDate, format: .dateTime.month(.abbreviated).year())
                            .bold()
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .allowsTightening(true)
                }
            }
            .font(.headline)
            .foregroundStyle(.secondary)
            
            // Primary content (title-sized)
            primaryContent
                .if(isLocked) {
                    $0.padding(.bottom)
                }
            
            // Secondary content (title2-sized)
            if isLocked == false {
                secondaryContent
            }
            
            // Tertiary content (title3-sized or with spacer)
            if isLocked == false {
                tertiaryContent
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: cardMaxHeight, alignment: .topLeading)
        .background {
            if let place = goal.place, let image = place.image {
                ZStack {
                    GoalImagePreview(data: image, maxHeight: cardMaxHeight)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.black.opacity(0.6))
                }
            } else {
                let goalColor = if let place = goal.place, place.image == nil {
                    Color.places
                } else if goal.career != nil {
                    Color.career
                } else if goal.financial != nil {
                    Color.financial
                } else if (goal.goods ?? []).isEmpty == false {
                    Color.goods
                } else {
                    Color.skills
                }
                
                ZStack(alignment: .topLeading) {
                    Circle()
                        .fill(goalColor.opacity(0.5))
                        .frame(width: 250, height: 250)
                        .blur(radius: 10)
                        .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? 1.15 : 0.95)
                                .offset(
                                    x: phase ? -55 : -75,
                                    y: phase ? -75 : -95
                                )
                        } animation: { phase in
                                .easeInOut(duration: animationDuration).delay(animationDelay)
                        }
                    
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [
                                    .clear,
                                    .clear,
                                    .clear,
                                    .clear,
                                    Color.app
                                ],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing
                              )
                        )
                        .frame(maxWidth: .infinity, maxHeight: cardMaxHeight)
                    
                    // In light mode the white text sits on a pale card; a darker
                    // scrim keeps it readable when Increase Contrast is on.
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.black.opacity(contrast == .increased ? 0.65 : 0.2))
                }
            }
        }
        .clipShape(.rect(cornerRadius: 8))
    }
    
    @ViewBuilder
    private var primaryContent: some View {
        if let place = goal.place {
            Text(place.name)
                .font(.title)
                .bold()
                .lineLimit(2)
        } else if let career = goal.career {
            Text(career.title)
                .font(.title)
                .bold()
                .lineLimit(2)
        } else if let financial = goal.financial {
            CurrencyText(amount: financial.income, font: .title)
                .bold()
                .lineLimit(2)
        } else {
            goodsAndSkills(font: .title)
        }
    }
    
    @ViewBuilder
    private var secondaryContent: some View {
        if goal.place != nil, let career = goal.career {
            Text(career.title)
                .font(.title2)
        } else if goal.place == nil, goal.career != nil, let financial = goal.financial {
            CurrencyText(amount: financial.income, font: .title2)
        } else if goal.place != nil, goal.career == nil, let financial = goal.financial {
            CurrencyText(amount: financial.income, font: .title2)
        }
    }
    
    @ViewBuilder
    private var tertiaryContent: some View {
        let hasPlace = goal.place != nil
        let hasCareer = goal.career != nil
        let hasFinancial = goal.financial != nil
        
        let showsGoodsAndSkills = (hasPlace && hasCareer) ||
        (hasCareer && hasFinancial) ||
        (hasPlace && hasFinancial) ||
        (!hasPlace && !hasCareer && hasFinancial) ||
        (hasPlace && !hasCareer && !hasFinancial)
        
        if hasPlace && hasCareer, let financial = goal.financial {
            CurrencyText(amount: financial.income, font: .title3)
            
            if (goal.goods ?? []).isEmpty == false || (goal.skills ?? []).isEmpty == false {
                Spacer(minLength: 32)
                goodsAndSkills(font: .title3)
            }
        } else if showsGoodsAndSkills {
            Spacer(minLength: 32)
            goodsAndSkills(font: .title3)
        }
    }
    
    @ViewBuilder
    private func goodsAndSkills(font: Font) -> some View {
        HStack {
            if (goal.goods ?? []).isEmpty == false {
                Text("Goods")
            }
            
            if (goal.goods ?? []).isEmpty == false && (goal.skills ?? []).isEmpty == false {
                Text("**+**")
            }
            
            if (goal.skills ?? []).isEmpty == false {
                Text("Skills")
            }
        }
        .font(font)
        .lineLimit(1)
    }
}
