//
//  LifeGoalsMindMapScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import SwiftUI

struct LifeGoalsMindMapScreen: View {
    let goals: [LifeGoal]
    let centerGoal: LifeGoal

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor

    @State private var committedScale: CGFloat = 1
    @State private var selectedGoal: LifeGoal?
    @GestureState private var gestureScale: CGFloat = 1

    private let centerAnchorID = "all-life-goals-center"
    private let nodeDiameter: CGFloat = 130
    private let nodeSpacing: CGFloat = 260
    private let verticalAmplitude: CGFloat = 90
    private let canvasHeight: CGFloat = 1200
    private let minScale: CGFloat = 0.5
    private let maxScale: CGFloat = 2.5

    private var effectiveScale: CGFloat {
        min(max(committedScale * gestureScale, minScale), maxScale)
    }

    var body: some View {
        // Sort once per body evaluation; `startDate` is derived from each goal's
        // children, so recomputing it per node/edge would be quadratic.
        let layout = Layout(
            goals: goals,
            centerGoal: centerGoal,
            nodeSpacing: nodeSpacing,
            verticalAmplitude: verticalAmplitude,
            canvasHeight: canvasHeight
        )

        ScrollViewReader { proxy in
            ScrollView([.horizontal, .vertical]) {
                GlassEffectContainer(spacing: 16) {
                    canvasContent(layout: layout)
                        .onTapGesture(count: 2) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                                committedScale = 1
                                proxy.scrollTo(centerAnchorID, anchor: .center)
                            }
                        }
                }
                .scaleEffect(effectiveScale, anchor: .center)
            }
            .defaultScrollAnchor(.center)
            .scrollIndicators(.hidden)
            .simultaneousGesture(
                MagnifyGesture()
                    .updating($gestureScale) { value, state, _ in
                        state = value.magnification
                    }
                    .onEnded { value in
                        let next = committedScale * value.magnification
                        committedScale = min(max(next, minScale), maxScale)
                    }
            )
            .navigationDestination(item: $selectedGoal) { goal in
                LifeGoalMindMapScreen(goal: goal)
            }
            .navigationTitle("Mind Map")
        }
    }

    @ViewBuilder
    private func canvasContent(layout: Layout) -> some View {
        ZStack {
            Canvas { context, size in
                drawDots(in: context, size: size)
            }

            Canvas { context, size in
                drawEdges(in: context, layout: layout)
            }

            Color.clear
                .frame(width: 1, height: 1)
                .position(x: layout.nodePosition(at: layout.centerIndex).x, y: canvasHeight / 2)
                .id(centerAnchorID)

            ForEach(layout.sortedGoals.enumerated(), id: \.element.id) { index, goal in
                lifeGoalNode(goal: goal, position: layout.nodePosition(at: index))
            }
        }
        .frame(width: layout.canvasWidth, height: canvasHeight)
    }

    // MARK: - Drawing

    private func drawDots(in context: GraphicsContext, size: CGSize) {
        let spacing: CGFloat = 40
        let radius: CGFloat = 1.5
        let dotColor = GraphicsContext.Shading.color(.secondary.opacity(0.18))

        var y: CGFloat = spacing
        while y < size.height {
            var x: CGFloat = spacing
            while x < size.width {
                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: dotColor)
                x += spacing
            }
            y += spacing
        }
    }

    private func drawEdges(in context: GraphicsContext, layout: Layout) {
        let sortedGoals = layout.sortedGoals
        guard sortedGoals.count >= 2 else { return }
        for index in 0..<(sortedGoals.count - 1) {
            let from = layout.nodePosition(at: index)
            let to = layout.nodePosition(at: index + 1)
            let category = rootCategory(for: sortedGoals[index])

            var path = Path()
            path.move(to: from)
            path.addLine(to: to)
            context.stroke(
                path,
                with: .color(category.color.opacity(0.55)),
                style: .init(lineWidth: 2, lineCap: .round)
            )
        }
    }

    // MARK: - Nodes

    @ViewBuilder
    private func lifeGoalNode(goal: LifeGoal, position: CGPoint) -> some View {
        let category = rootCategory(for: goal)
        let isCenter = goal.id == centerGoal.id
        let diameter = isCenter ? nodeDiameter * 1.15 : nodeDiameter

        Button {
            selectedGoal = goal
        } label: {
            MindMapNodeView(
                diameter: diameter,
                color: category.color,
                icon: category.icon,
                title: rootTitle(for: goal, category: category),
                subtitle: goal.startDate.formatted(.dateTime.month(.abbreviated).year()),
                image: rootImage(for: goal, category: category),
                badge: nil,
                titleFont: isCenter ? .headline : .subheadline,
                isExpanded: false
            )
            .opacity(goal.completed ? 0.5 : 1)
            .overlay(alignment: .top) {
                // A completed goal is otherwise only dimmed.
                if differentiateWithoutColor && goal.completed {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityValue(goal.completed ? String(localized: ".completed", defaultValue: "Completed") : "")
        .modifier(MindMapZoomActions(scale: $committedScale, range: minScale...maxScale))
        .position(position)
    }

    // MARK: - Layout

    /// Node layout derived from the goals sorted by `startDate`, computed once per render.
    private struct Layout {
        let sortedGoals: [LifeGoal]
        let centerIndex: Int
        let canvasWidth: CGFloat
        let nodeSpacing: CGFloat
        let verticalAmplitude: CGFloat
        let canvasHeight: CGFloat

        init(goals: [LifeGoal], centerGoal: LifeGoal, nodeSpacing: CGFloat, verticalAmplitude: CGFloat, canvasHeight: CGFloat) {
            let sorted = goals.sorted { $0.startDate < $1.startDate }
            self.sortedGoals = sorted
            self.centerIndex = sorted.firstIndex(where: { $0.id == centerGoal.id }) ?? 0
            self.canvasWidth = max(canvasHeight, CGFloat(sorted.count) * nodeSpacing + 600)
            self.nodeSpacing = nodeSpacing
            self.verticalAmplitude = verticalAmplitude
            self.canvasHeight = canvasHeight
        }

        func nodePosition(at index: Int) -> CGPoint {
            let centerX = canvasWidth / 2
            let centerY = canvasHeight / 2
            let offset = CGFloat(index - centerIndex) * nodeSpacing
            let x = centerX + offset
            let y = centerY + (index % 2 == 0 ? -verticalAmplitude : verticalAmplitude)
            return CGPoint(x: x, y: y)
        }
    }

    // MARK: - Goal Resolution Helpers

    private func rootCategory(for goal: LifeGoal) -> MindMapCategory {
        if goal.place != nil { return .place }
        if goal.career != nil { return .career }
        if goal.financial != nil { return .financial }
        if !goal.notNullGoods.isEmpty { return .goods }
        return .skills
    }

    private func rootTitle(for goal: LifeGoal, category: MindMapCategory) -> String {
        switch category {
        case .place: return goal.place?.name ?? ""
        case .career: return goal.career?.title ?? ""
        case .financial: return String(localized: ".financialMilestone", defaultValue: "Financial Milestone")
        case .goods: return goal.notNullGoods.min { $0.dueDate < $1.dueDate }?.name ?? ""
        case .skills: return goal.notNullSkills.min { $0.dueDate < $1.dueDate }?.name ?? ""
        }
    }

    private func rootImage(for goal: LifeGoal, category: MindMapCategory) -> Data? {
        switch category {
        case .place: return goal.place?.image
        case .goods: return goal.notNullGoods.min { $0.dueDate < $1.dueDate }?.image
        case .skills: return goal.notNullSkills.min { $0.dueDate < $1.dueDate }?.image
        case .career, .financial: return nil
        }
    }
}
