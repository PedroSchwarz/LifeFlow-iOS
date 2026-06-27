//
//  LifeGoalMindMapScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 27/06/26.
//

import SwiftUI

struct LifeGoalMindMapScreen: View {
    let goal: LifeGoal

    @State private var expanded: Set<MindMapCategory> = []
    @State private var committedScale: CGFloat = 1
    @GestureState private var gestureScale: CGFloat = 1

    private let canvasSize: CGFloat = 1600
    private let rootDiameter: CGFloat = 160
    private let branchDiameter: CGFloat = 120
    private let leafDiameter: CGFloat = 90
    private let branchDistance: CGFloat = 280
    private let leafDistance: CGFloat = 150
    private let minScale: CGFloat = 0.5
    private let maxScale: CGFloat = 2.5

    private var effectiveScale: CGFloat {
        min(max(committedScale * gestureScale, minScale), maxScale)
    }
    
    private var sortedGoods: [GoodGoal] {
        goal.notNullGoods.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var sortedSkills: [SkillGoal] {
        goal.notNullSkills.sorted { $0.dueDate < $1.dueDate }
    }
    
    private var rootCategory: MindMapCategory {
        if goal.place != nil { return .place }
        if goal.career != nil { return .career }
        if goal.financial != nil { return .financial }
        if !sortedGoods.isEmpty { return .goods }
        return .skills
    }
    
    private var branches: [MindMapBranch] {
        var result: [MindMapBranch] = []
        if rootCategory != .place, let place = goal.place {
            result.append(.branch(for: place))
        }
        if rootCategory != .career, let career = goal.career {
            result.append(.branch(for: career))
        }
        if rootCategory != .financial, let financial = goal.financial {
            result.append(.branch(for: financial))
        }
        if rootCategory != .goods, !sortedGoods.isEmpty {
            result.append(.branch(forGoods: sortedGoods))
        }
        if rootCategory != .skills, !sortedSkills.isEmpty {
            result.append(.branch(forSkills: sortedSkills))
        }
        return result
    }
    
    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            GlassEffectContainer(spacing: 16) {
                ZStack {
                    Canvas { context, size in
                        drawEdges(in: context, size: size)
                    }

                    rootNode
                        .position(x: canvasSize / 2, y: canvasSize / 2)

                    ForEach(branches) { branch in
                        branchView(for: branch)
                    }
                }
                .frame(width: canvasSize, height: canvasSize)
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
        .navigationTitle("Mind Map")
    }
    
    // MARK: - Drawing
    
    private func drawEdges(in context: GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)

        for branch in branches {
            let branchPos = position(angle: branch.category.angle, distance: branchDistance, around: center)

            var rootPath = Path()
            rootPath.move(to: center)
            rootPath.addLine(to: branchPos)
            context.stroke(
                rootPath,
                with: .color(branch.category.color.opacity(0.55)),
                style: .init(lineWidth: 2, lineCap: .round)
            )
        }
    }
    
    // MARK: - Root Node
    
    @ViewBuilder
    private var rootNode: some View {
        MindMapNodeView(
            diameter: rootDiameter,
            color: rootCategory.color,
            icon: rootCategory.icon,
            title: rootTitle,
            subtitle: rootSubtitle,
            image: rootImage,
            badge: nil,
            titleFont: .headline,
            isExpanded: false
        )
    }
    
    private var rootTitle: String {
        switch rootCategory {
        case .place: return goal.place?.name ?? ""
        case .career: return goal.career?.title ?? ""
        case .financial: return String(localized: ".financialMilestone", defaultValue: "Financial Milestone")
        case .goods: return sortedGoods.first?.name ?? ""
        case .skills: return sortedSkills.first?.name ?? ""
        }
    }
    
    private var rootSubtitle: String? {
        let date: Date? = switch rootCategory {
        case .place: goal.place?.dueDate
        case .career: goal.career?.dueDate
        case .financial: goal.financial?.dueDate
        case .goods: sortedGoods.first?.dueDate
        case .skills: sortedSkills.first?.dueDate
        }
        return date?.formatted(.dateTime.month(.abbreviated).year())
    }
    
    private var rootImage: Data? {
        switch rootCategory {
        case .place: return goal.place?.image
        case .goods: return sortedGoods.first?.image
        case .skills: return sortedSkills.first?.image
        case .career, .financial: return nil
        }
    }
    
    // MARK: - Branch Nodes
    
    @ViewBuilder
    private func branchView(for branch: MindMapBranch) -> some View {
        let center = CGPoint(x: canvasSize / 2, y: canvasSize / 2)
        let branchPos = position(angle: branch.category.angle, distance: branchDistance, around: center)
        
        Group {
            MindMapNodeView(
                diameter: branchDiameter,
                color: branch.category.color,
                icon: branch.category.icon,
                title: branch.title,
                subtitle: branch.subtitle,
                image: branch.imageData,
                badge: branch.isCluster ? "\(branch.items.count)" : nil,
                titleFont: .subheadline,
                isExpanded: expanded.contains(branch.category)
            )
            .contentShape(.circle)
            .onTapGesture {
                guard branch.isCluster else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    if expanded.contains(branch.category) {
                        expanded.remove(branch.category)
                    } else {
                        expanded.insert(branch.category)
                    }
                }
            }
            .sensoryFeedback(.impact(weight: .light), trigger: expanded.contains(branch.category))
            .position(x: branchPos.x, y: branchPos.y)
            
            if branch.isCluster {
                let angles = leafAngles(parent: branch.category.angle, count: branch.items.count)
                let isExpanded = expanded.contains(branch.category)

                ForEach(Array(angles.enumerated()), id: \.offset) { index, angle in
                    let leafPos = position(angle: angle, distance: leafDistance, around: branchPos)
                    MindMapConnector(from: branchPos, to: leafPos)
                        .trim(from: 0, to: isExpanded ? 1 : 0)
                        .stroke(
                            branch.category.color.opacity(0.4),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [4, 4])
                        )
                        .frame(width: canvasSize, height: canvasSize)
                        .zIndex(-100)
                }

                if isExpanded {
                    ForEach(Array(branch.items.enumerated()), id: \.element.id) { index, item in
                        let leafPos = position(angle: angles[index], distance: leafDistance, around: branchPos)
                        MindMapNodeView(
                            diameter: leafDiameter,
                            color: branch.category.color,
                            icon: branch.category.icon,
                            title: item.title,
                            subtitle: item.subtitle,
                            image: item.imageData,
                            badge: nil,
                            titleFont: .caption,
                            isExpanded: false
                        )
                        .transition(.scale.combined(with: .opacity))
                        .position(x: leafPos.x, y: leafPos.y)
                    }
                }
            }
        }
    }
    
    // MARK: - Geometry Helpers
    
    private func position(angle: Angle, distance: CGFloat, around center: CGPoint) -> CGPoint {
        CGPoint(
            x: center.x + CGFloat(cos(angle.radians)) * distance,
            y: center.y + CGFloat(sin(angle.radians)) * distance
        )
    }
    
    private func leafAngles(parent: Angle, count: Int) -> [Angle] {
        guard count > 0 else { return [] }
        if count == 1 { return [parent] }
        let arcWidth: Double = .pi * 0.7
        let step = arcWidth / Double(count - 1)
        let start = parent.radians - arcWidth / 2
        return (0..<count).map { Angle(radians: start + Double($0) * step) }
    }
}

// MARK: - Category

enum MindMapCategory: Hashable {
    case place
    case career
    case financial
    case goods
    case skills
    
    var color: Color {
        switch self {
        case .place: return .places
        case .career: return .career
        case .financial: return .financial
        case .goods: return .goods
        case .skills: return .skills
        }
    }
    
    var icon: String {
        switch self {
        case .place: return "mountain.2"
        case .career: return "briefcase"
        case .financial: return "chart.bar"
        case .goods: return "building"
        case .skills: return "brain.head.profile"
        }
    }
    
    // Screen-space angle (y-axis down). 72° spacing keeps the layout
    // visually balanced even when the root category is one of the five.
    var angle: Angle {
        switch self {
        case .place: return .degrees(-90)
        case .career: return .degrees(-18)
        case .financial: return .degrees(54)
        case .goods: return .degrees(126)
        case .skills: return .degrees(-162)
        }
    }
}

// MARK: - Branch Model

struct MindMapItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String?
    let imageData: Data?
}

struct MindMapBranch: Identifiable {
    let category: MindMapCategory
    let title: String
    let subtitle: String?
    let imageData: Data?
    let items: [MindMapItem]
    
    var id: MindMapCategory { category }
    var isCluster: Bool { !items.isEmpty }
}

private extension MindMapBranch {
    static func branch(for place: PlaceGoal) -> MindMapBranch {
        MindMapBranch(
            category: .place,
            title: place.name,
            subtitle: place.dueDate.formatted(.dateTime.month(.abbreviated).year()),
            imageData: place.image,
            items: []
        )
    }
    
    static func branch(for career: CareerGoal) -> MindMapBranch {
        let subtitleParts = [career.title, career.companyName].filter { !$0.isEmpty }
        return MindMapBranch(
            category: .career,
            title: subtitleParts.first ?? String(localized: ".career", defaultValue: "Career"),
            subtitle: career.dueDate.formatted(.dateTime.month(.abbreviated).year()),
            imageData: nil,
            items: []
        )
    }
    
    static func branch(for financial: FinancialGoal) -> MindMapBranch {
        MindMapBranch(
            category: .financial,
            title: String(localized: ".financialMilestone", defaultValue: "Financial Milestone"),
            subtitle: financial.dueDate.formatted(.dateTime.month(.abbreviated).year()),
            imageData: nil,
            items: []
        )
    }
    
    static func branch(forGoods goods: [GoodGoal]) -> MindMapBranch {
        if goods.count == 1, let only = goods.first {
            return MindMapBranch(
                category: .goods,
                title: only.name,
                subtitle: only.dueDate.formatted(.dateTime.month(.abbreviated).year()),
                imageData: only.image,
                items: []
            )
        }
        return MindMapBranch(
            category: .goods,
            title: String(localized: ".goods", defaultValue: "Goods"),
            subtitle: nil,
            imageData: nil,
            items: goods.map { good in
                MindMapItem(
                    id: good.id.uuidString,
                    title: good.name,
                    subtitle: good.dueDate.formatted(.dateTime.month(.abbreviated).year()),
                    imageData: good.image
                )
            }
        )
    }
    
    static func branch(forSkills skills: [SkillGoal]) -> MindMapBranch {
        if skills.count == 1, let only = skills.first {
            return MindMapBranch(
                category: .skills,
                title: only.name,
                subtitle: only.dueDate.formatted(.dateTime.month(.abbreviated).year()),
                imageData: only.image,
                items: []
            )
        }
        return MindMapBranch(
            category: .skills,
            title: String(localized: ".lifegoal.skills", defaultValue: "Skills"),
            subtitle: nil,
            imageData: nil,
            items: skills.map { skill in
                MindMapItem(
                    id: skill.id.uuidString,
                    title: skill.name,
                    subtitle: skill.dueDate.formatted(.dateTime.month(.abbreviated).year()),
                    imageData: skill.image
                )
            }
        )
    }
}

// MARK: - Connector Shape

struct MindMapConnector: Shape {
    let from: CGPoint
    let to: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        return path
    }
}

// MARK: - Node View

struct MindMapNodeView: View {
    let diameter: CGFloat
    let color: Color
    let icon: String
    let title: String
    let subtitle: String?
    let image: Data?
    let badge: String?
    let titleFont: Font
    let isExpanded: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                circleBody
                
                if let badge {
                    Text(badge)
                        .font(.caption2)
                        .padding(.horizontal, 4)
                        .frame(minWidth: 24, minHeight: 24)
                        .background { isExpanded ? color.opacity(0.5) : Color.clear }
                        .clipShape(.circle)
                        .overlay { Circle().stroke(color, lineWidth: 2) }
                        .offset(x: diameter / 2 - 16, y: -diameter / 2 + 16)
                }
            }
            .shadow(color: color.opacity(0.15), radius: 6, y: 3)
            
            VStack(spacing: 2) {
                Text(title)
                    .font(titleFont)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                }
            }
            .frame(width: diameter * 1.6)
        }
    }
    
    @ViewBuilder
    private var circleBody: some View {
        let scale = diameter * 0.8
        
        if let image, let uiImage = UIImage(data: image) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: scale, height: scale)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .stroke(color, lineWidth: 3)
                }
        } else {
            Image(systemName: icon)
                .font(.system(size: diameter * 0.2, weight: .medium))
                .foregroundStyle(color)
                .frame(width: scale, height: scale)
                .glassEffect(.regular, in: .circle)
        }
    }
}
