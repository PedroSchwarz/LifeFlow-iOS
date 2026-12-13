//
//  GoalTimeline.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoalTimeline: View {
    var centered: Bool = false
    let color: Color
    
    var body: some View {
        VStack {
            if centered {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.5))
                    .frame(maxWidth: 2, maxHeight: .infinity)
            }
            
            Circle()
                .stroke(color, lineWidth: 2)
                .frame(width: 10, height: 10)
            
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.5))
                .frame(maxWidth: 2, maxHeight: .infinity)
        }
    }
}

#Preview {
    GoalTimeline(centered: false, color: .red)
}

/// The timeline turned on its side, across the top of a card in a grid: a
/// dot, then a track that fills with `progress` (0 to 1) when given.
struct TimelineTrack: View {
    let color: Color
    var progress: Double? = nil
    var completed: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(completed ? .green : .clear)
                .overlay {
                    Circle()
                        .stroke(color, lineWidth: 2)
                        .opacity(completed ? 0 : 1)
                }
                .frame(width: 10, height: 10)

            Capsule()
                .fill(color.opacity(progress == nil ? 0.5 : 0.2))
                .frame(height: progress == nil ? 2 : 4)
                .overlay(alignment: .leading) {
                    if let progress {
                        GeometryReader { proxy in
                            Capsule()
                                .fill(completed ? Color.green : color)
                                .frame(width: proxy.size.width * min(max(progress, 0), 1))
                        }
                    }
                }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: completed)
        .accessibilityHidden(true)
    }
}

/// A category's micro goals on wide windows (iPad, iPhone Duo): cards side
/// by side, each under its own stretch of timeline. Swipe actions only work
/// in a list row, so the same actions are in a context menu.
struct MicroGoalTimelineGrid<Item: Identifiable, Card: View, Actions: View>: View {
    let items: [Item]
    let color: Color
    @ViewBuilder let card: (Item) -> Card
    @ViewBuilder let actions: (Item) -> Actions

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16, alignment: .top)], spacing: 28) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 12) {
                    TimelineTrack(color: color)
                    card(item)
                }
                .contentShape(.rect)
                .contextMenu { actions(item) }
            }
        }
    }
}

/// The swipe actions of a micro goal, as context menu items.
struct MicroGoalMenuActions: View {
    @Bindable private var subscriptionService = SubscriptionsService.shared

    let lifeGoal: LifeGoal?
    let onOpenLifeGoal: (LifeGoal) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        if let lifeGoal {
            Button(String(localized: ".openLifeGoal", defaultValue: "Open Life Goal"), systemImage: "staroflife") {
                onOpenLifeGoal(lifeGoal)
            }
            .disabled(subscriptionService.isPremium == false)
        }

        Button(String(localized: ".edit", defaultValue: "Edit"), systemImage: "pencil", action: onEdit)

        Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
    }
}
