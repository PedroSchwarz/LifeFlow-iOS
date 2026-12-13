//
//  LifeGoalInsightsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import SwiftUI

struct LifeGoalInsightsSheet: View {
    let goal: LifeGoal

    @AppStorage("financialCurrency") private var currency: String = "USD"
    @Environment(\.dismiss) private var dismiss
    @State private var state: GenerationState = .loading
    /// Bumped by "Try Again" to restart generation via `.task(id:)`, so the
    /// request is tied to the sheet's lifetime and cancelled on dismiss.
    @State private var generationAttempt = 0

    private let service = AILifeGoalInsightsService.shared

    init(goal: LifeGoal) {
        self.goal = goal
    }

    #if DEBUG
    /// Shown instead of generating, for App Store screenshots.
    private var sample: LifeGoalInsights?

    init(goal: LifeGoal, sample: LifeGoalInsights) {
        self.goal = goal
        self.sample = sample
        _state = State(initialValue: .loaded(sample))
    }
    #endif

    private enum GenerationState {
        case loading
        case loaded(LifeGoalInsights)
        case failed
    }

    var body: some View {
        NavigationStack {
            Group {
                switch state {
                case .loading:
                    loadingView
                case .loaded(let insights):
                    insightsContent(insights)
                case .failed:
                    errorView
                }
            }
            .navigationTitle("Plan Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .task(id: generationAttempt) {
            await generate()
        }
    }

    // MARK: - States

    private var loadingView: some View {
        ZStack {
            AnimatedMeshGradient()
                .ignoresSafeArea()
                .mask {
                    RoundedRectangle(cornerRadius: 60)
                        .stroke(style: .init(lineWidth: 30, lineCap: .round, lineJoin: .round))
                        .blur(radius: 30)
                }
            
            Text("Analyzing your plan…")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var errorView: some View {
        ContentUnavailableView {
            Label("Couldn't analyze plan", systemImage: "exclamationmark.triangle")
        } description: {
            Text("Try again in a moment.")
        } actions: {
            Button("Try Again") {
                generationAttempt += 1
            }
            .buttonStyle(.glass)
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func insightsContent(_ insights: LifeGoalInsights) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                overallScoreView(insights)

                dimensionScoresView(insights.dimensionScores)

                if !insights.findings.isEmpty {
                    findingsSection(insights.findings)
                }

                if !insights.assetTimelines.isEmpty {
                    assetTimelinesSection(insights.assetTimelines)
                }

                if !insights.conflicts.isEmpty {
                    bulletSection(
                        title: String(localized: ".conflicts", defaultValue: "Conflicts"),
                        icon: "exclamationmark.triangle.fill",
                        color: .red,
                        items: insights.conflicts,
                        bulletSymbol: "exclamationmark"
                    )
                }

                if !insights.missingGoals.isEmpty {
                    bulletSection(
                        title: String(localized: ".worthAdding", defaultValue: "Worth Adding"),
                        icon: "plus.circle.fill",
                        color: .orange,
                        items: insights.missingGoals,
                        bulletSymbol: "plus"
                    )
                }

                if !insights.recommendations.isEmpty {
                    recommendationsSection(insights.recommendations)
                }

                if !insights.assumptions.isEmpty {
                    assumptionsSection(insights.assumptions)
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Overall Score

    private func overallScoreView(_ insights: LifeGoalInsights) -> some View {
        let color = scoreColor(insights.overallScore)
        return VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.18), lineWidth: 14)

                Circle()
                    .trim(from: 0, to: CGFloat(min(max(insights.overallScore, 0), 100)) / 100)
                    .stroke(color, style: .init(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(insights.overallScore)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(color)
                    Text("Match Score")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 170, height: 170)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Match Score")
            .accessibilityValue(scoreDescription(insights.overallScore))

            Text(insights.summary)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Dimension Scores

    private func dimensionScoresView(_ scores: DimensionScores) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dimensions")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 14) {
                dimensionBar(String(localized: ".careerFit", defaultValue: "Career fit"), score: scores.careerFit, color: .career)
                dimensionBar(String(localized: ".locationFit", defaultValue: "Location fit"), score: scores.locationFit, color: .places)
                dimensionBar(String(localized: ".financialFit", defaultValue: "Financial fit"), score: scores.financialFit, color: .financial)
                dimensionBar(String(localized: ".assetAffordability", defaultValue: "Asset affordability"), score: scores.assetAffordability, color: .goods)
                dimensionBar(String(localized: ".skillReadiness", defaultValue: "Skill readiness"), score: scores.skillReadiness, color: .skills)
            }
        }
    }

    private func dimensionBar(_ title: String, score: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline)
                Spacer()
                Text("\(score)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(color)
                    .monospacedDigit()
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(color.opacity(0.15))
                    Capsule()
                        .fill(color)
                        .frame(width: proxy.size.width * CGFloat(min(max(score, 0), 100)) / 100)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(scoreDescription(score))
    }

    // MARK: - Findings

    private func findingsSection(_ findings: [Finding]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What we see")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(findings.enumerated(), id: \.offset) { _, finding in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: finding.severity.icon)
                            .foregroundStyle(finding.severity.color)
                            .font(.title3)
                            .frame(width: 24)
                            .accessibilityLabel(finding.severity.accessibilityLabel)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(finding.dimension.label)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)
                            Text(finding.message)
                                .font(.subheadline)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - Asset Timelines

    private func assetTimelinesSection(_ timelines: [AssetTimeline]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Time to Afford", systemImage: "calendar")
                .font(.headline)
                .foregroundStyle(.goods)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 14) {
                ForEach(timelines.enumerated(), id: \.offset) { _, timeline in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(timeline.assetName)
                                .font(.subheadline.weight(.semibold))
                            Text(timeline.reasoning)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 12)

                        VStack(alignment: .trailing, spacing: 0) {
                            Text("\(timeline.estimatedYears)")
                                .font(.title2.bold())
                                .foregroundStyle(.goods)
                                .monospacedDigit()
                            Text(timeline.estimatedYears == 1 ? "year" : "years")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - Bullet Sections (Conflicts / Missing Goals)

    private func bulletSection(
        title: String,
        icon: String,
        color: Color,
        items: [String],
        bulletSymbol: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 10) {
                ForEach(items.enumerated(), id: \.offset) { _, item in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: bulletSymbol)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(color)
                            .frame(width: 16)
                            .padding(.top, 3)
                            .accessibilityHidden(true)
                        Text(item)
                            .font(.subheadline)
                    }
                }
            }
        }
    }

    // MARK: - Recommendations

    private func recommendationsSection(_ recommendations: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(String(localized: ".nextSteps", defaultValue: "Next Steps"), systemImage: "arrow.up.right")
                .font(.headline)
                .foregroundStyle(.blue)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(recommendations.enumerated(), id: \.offset) { index, rec in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1).")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.blue)
                            .monospacedDigit()
                        Text(rec)
                            .font(.subheadline)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - Assumptions

    private func assumptionsSection(_ assumptions: [String]) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(assumptions.enumerated(), id: \.offset) { _, assumption in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.top, 3)
                            .accessibilityHidden(true)
                        Text(assumption)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.top, 8)
        } label: {
            Label(String(localized: ".assumptions", defaultValue: "Assumptions"), systemImage: "info.circle")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Helpers

    private func scoreDescription(_ score: Int) -> String {
        String(localized: ".scoreOutOf100", defaultValue: "\(score) out of 100")
    }

    private func scoreColor(_ score: Int) -> Color {
        switch score {
        case ..<31: return .red
        case 31..<51: return .orange
        case 51..<71: return .yellow
        case 71..<86: return .green
        default: return .mint
        }
    }

    @MainActor
    private func generate() async {
        #if DEBUG
        if sample != nil { return }
        #endif
        state = .loading
        do {
            let insights = try await service.generate(for: goal, currency: currency)
            state = .loaded(insights)
        } catch is CancellationError {
            // Sheet was dismissed or a retry superseded this attempt.
        } catch {
            #if DEBUG
            print("Life goal insights generation error: \(error)")
            #endif
            state = .failed
        }
    }
}

// MARK: - Severity & Dimension Extensions

private extension FindingSeverity {
    var color: Color {
        switch self {
        case .strength: return .green
        case .neutral: return .secondary
        case .concern: return .orange
        case .blocker: return .red
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .strength: return String(localized: ".severity.strength", defaultValue: "Strength")
        case .neutral: return String(localized: ".severity.neutral", defaultValue: "Note")
        case .concern: return String(localized: ".severity.concern", defaultValue: "Concern")
        case .blocker: return String(localized: ".severity.blocker", defaultValue: "Blocker")
        }
    }

    var icon: String {
        switch self {
        case .strength: return "checkmark.seal.fill"
        case .neutral: return "info.circle.fill"
        case .concern: return "exclamationmark.triangle.fill"
        case .blocker: return "xmark.octagon.fill"
        }
    }
}

private extension FindingDimension {
    var label: String {
        switch self {
        case .career: return String(localized: ".career", defaultValue: "Career")
        case .location: return String(localized: ".place", defaultValue: "Location")
        case .financial: return String(localized: ".finances", defaultValue: "Financial")
        case .assets: return String(localized: ".goods", defaultValue: "Assets")
        case .skills: return String(localized: ".lifegoal.skills", defaultValue: "Skills")
        case .crossCutting: return String(localized: ".crossCutting", defaultValue: "Cross-cutting")
        }
    }
}
