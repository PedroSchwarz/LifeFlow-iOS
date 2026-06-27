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
    @State private var detail: MindMapDetail?
    @State private var shareItem: MindMapShareItem?
    @GestureState private var gestureScale: CGFloat = 1

    private let centerAnchorID = "mind-map-center"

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
        ScrollViewReader { proxy in
            ScrollView([.horizontal, .vertical]) {
                GlassEffectContainer(spacing: 16) {
                    canvasContent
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
            .safeAreaInset(edge: .top) {
                LifeGoalDatesHeader(startDate: goal.startDate, endDate: goal.endDate)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(.thinMaterial, in: .capsule)
                    .padding(.horizontal)
            }
            .toolbar {
                ToolbarItem {
                    Button {
                        if let image = renderSnapshot() {
                            shareItem = MindMapShareItem(image: image)
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(item: $detail) { detail in
                MindMapNodeSheet(detail: detail)
            }
            .sheet(item: $shareItem) { item in
                MindMapShareSheet(image: item.image)
            }
            .navigationTitle("Mind Map")
        }
    }

    @ViewBuilder
    private var canvasContent: some View {
        ZStack {
            Canvas { context, size in
                drawDots(in: context, size: size)
            }

            Canvas { context, size in
                drawEdges(in: context, size: size)
            }

            Color.clear
                .frame(width: 1, height: 1)
                .position(x: canvasSize / 2, y: canvasSize / 2)
                .id(centerAnchorID)

            rootNode
                .position(x: canvasSize / 2, y: canvasSize / 2)

            ForEach(branches) { branch in
                branchView(for: branch)
            }
        }
        .frame(width: canvasSize, height: canvasSize)
    }

    @MainActor
    private func renderSnapshot() -> UIImage? {
        let view = GlassEffectContainer(spacing: 16) {
            canvasContent
        }
        .background(Color(.systemBackground))

        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        return renderer.uiImage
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
        .contentShape(.circle)
        .onTapGesture {
            if let rootDetail { detail = rootDetail }
        }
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

    private var rootDetail: MindMapDetail? {
        switch rootCategory {
        case .place: return goal.place.map { .place($0) }
        case .career: return goal.career.map { .career($0) }
        case .financial: return goal.financial.map { .financial($0) }
        case .goods: return sortedGoods.first.map { .good($0) }
        case .skills: return sortedSkills.first.map { .skill($0) }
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
                if branch.isCluster {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        if expanded.contains(branch.category) {
                            expanded.remove(branch.category)
                        } else {
                            expanded.insert(branch.category)
                        }
                    }
                } else if let branchDetail = branch.detail {
                    detail = branchDetail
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
                        .contentShape(.circle)
                        .onTapGesture {
                            detail = item.detail
                        }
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

// MARK: - Detail Routing

enum MindMapDetail: Identifiable {
    case place(PlaceGoal)
    case career(CareerGoal)
    case financial(FinancialGoal)
    case good(GoodGoal)
    case skill(SkillGoal)

    var id: String {
        switch self {
        case .place(let p): return "place-\(p.id.uuidString)"
        case .career(let c): return "career-\(c.id.uuidString)"
        case .financial(let f): return "financial-\(f.id.uuidString)"
        case .good(let g): return "good-\(g.id.uuidString)"
        case .skill(let s): return "skill-\(s.id.uuidString)"
        }
    }
}

// MARK: - Branch Model

struct MindMapItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String?
    let imageData: Data?
    let detail: MindMapDetail
}

struct MindMapBranch: Identifiable {
    let category: MindMapCategory
    let title: String
    let subtitle: String?
    let imageData: Data?
    let items: [MindMapItem]
    let detail: MindMapDetail?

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
            items: [],
            detail: .place(place)
        )
    }

    static func branch(for career: CareerGoal) -> MindMapBranch {
        let subtitleParts = [career.title, career.companyName].filter { !$0.isEmpty }
        return MindMapBranch(
            category: .career,
            title: subtitleParts.first ?? String(localized: ".career", defaultValue: "Career"),
            subtitle: career.dueDate.formatted(.dateTime.month(.abbreviated).year()),
            imageData: nil,
            items: [],
            detail: .career(career)
        )
    }

    static func branch(for financial: FinancialGoal) -> MindMapBranch {
        MindMapBranch(
            category: .financial,
            title: String(localized: ".financialMilestone", defaultValue: "Financial Milestone"),
            subtitle: financial.dueDate.formatted(.dateTime.month(.abbreviated).year()),
            imageData: nil,
            items: [],
            detail: .financial(financial)
        )
    }

    static func branch(forGoods goods: [GoodGoal]) -> MindMapBranch {
        if goods.count == 1, let only = goods.first {
            return MindMapBranch(
                category: .goods,
                title: only.name,
                subtitle: only.dueDate.formatted(.dateTime.month(.abbreviated).year()),
                imageData: only.image,
                items: [],
                detail: .good(only)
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
                    imageData: good.image,
                    detail: .good(good)
                )
            },
            detail: nil
        )
    }

    static func branch(forSkills skills: [SkillGoal]) -> MindMapBranch {
        if skills.count == 1, let only = skills.first {
            return MindMapBranch(
                category: .skills,
                title: only.name,
                subtitle: only.dueDate.formatted(.dateTime.month(.abbreviated).year()),
                imageData: only.image,
                items: [],
                detail: .skill(only)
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
                    imageData: skill.image,
                    detail: .skill(skill)
                )
            },
            detail: nil
        )
    }
}

// MARK: - Detail Sheet

private struct MindMapNodeSheet: View {
    let detail: MindMapDetail

    var body: some View {
        switch detail {
        case .place(let place):
            PlaceMapSheet(place: place)
        case .career(let career):
            wrap(color: .career) {
                CareerItem(career: career, isLocked: false)
            }
        case .financial(let financial):
            wrap(color: .financial) {
                FinancialItem(financial: financial, isLocked: false)
            }
        case .good(let good):
            wrap(color: .goods) {
                GoodItem(good: good, collapsed: false)
            }
        case .skill(let skill):
            wrap(color: .skills) {
                SkillItem(skill: skill, collapsed: false)
            }
        }
    }

    @ViewBuilder
    private func wrap<Content: View>(color: Color, @ViewBuilder content: () -> Content) -> some View {
        NavigationStack {
            ScrollView {
                content()
                    .padding()
            }
            .scrollIndicators(.hidden)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Share

private struct MindMapShareItem: Identifiable {
    let id = UUID()
    let image: UIImage
}

private struct MindMapShareSheet: UIViewControllerRepresentable {
    let image: UIImage

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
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
