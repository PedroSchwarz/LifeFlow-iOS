//
//  CareerInsightsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import SwiftUI

struct CareerInsightsTarget: Identifiable {
    let goal: CareerGoal
    var id: UUID { goal.id }
}

struct CareerInsightsSheet: View {
    let target: CareerGoal
    let priorPaths: [CareerGoal]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var state: GenerationState = .loading
    /// Bumped by "Try Again" to restart generation via `.task(id:)`, so the
    /// request is tied to the sheet's lifetime and cancelled on dismiss.
    @State private var generationAttempt = 0

    private let service = AICareerInsightsService.shared

    private enum GenerationState {
        case loading
        case loaded(CareerInsights)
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
            .navigationTitle("Career Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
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

            Text("Analyzing your path…")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var errorView: some View {
        ContentUnavailableView {
            Label("Couldn't generate insights", systemImage: "exclamationmark.triangle")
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
    private func insightsContent(_ insights: CareerInsights) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                targetHeader

                section(title: String(localized: ".topCountries", defaultValue: "Top Countries & Salaries"), icon: "globe") {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(insights.topCountries.enumerated(), id: \.offset) { _, country in
                            VStack(alignment: .leading, spacing: 6) {
                                // Side by side, or stacked when the text is too large to share a line.
                                let layout = dynamicTypeSize.isAccessibilitySize
                                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
                                
                                layout {
                                    Text(country.country)
                                        .font(.headline)
                                    if dynamicTypeSize.isAccessibilitySize == false {
                                        Spacer(minLength: 12)
                                    }
                                    Text("\(formatted(country.salary.lowAnnual)) – \(formatted(country.salary.highAnnual)) \(country.salary.currency)")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.career)
                                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                                        .minimumScaleFactor(0.7)
                                }
                                Text(country.reason)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }

                if !insights.topRequirements.isEmpty {
                    section(title: String(localized: ".trendsAndTips", defaultValue: "Trends & Tips"), icon: "chart.line.uptrend.xyaxis") {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(insights.topRequirements.enumerated(), id: \.offset) { _, requirement in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.career)
                                        .font(.subheadline)
                                        .accessibilityHidden(true)
                                    Text(requirement)
                                        .font(.subheadline)
                                }
                            }
                        }
                    }
                }

                if !insights.progressionTips.isEmpty {
                    section(title: String(localized: ".howToGetThere", defaultValue: "How to Get There"), icon: "arrow.up.right") {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(insights.progressionTips.enumerated(), id: \.offset) { index, tip in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("\(index + 1).")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.career)
                                    Text(tip)
                                        .font(.subheadline)
                                }
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
    }

    private var targetHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(target.title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            if !target.companyName.isEmpty {
                Text(target.companyName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func section<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.career)
                .accessibilityAddTraits(.isHeader)

            content()
        }
    }

    // MARK: - Helpers

    /// Always groups with "," (matching the previous NumberFormatter setup) without
    /// allocating a formatter on every call.
    private func formatted(_ value: Int) -> String {
        value.formatted(.number.grouping(.automatic).locale(Locale(identifier: "en_US")))
    }

    @MainActor
    private func generate() async {
        state = .loading
        do {
            let insights = try await service.generate(for: target, priorPaths: priorPaths)
            state = .loaded(insights)
        } catch is CancellationError {
            // Sheet was dismissed or a retry superseded this attempt.
        } catch {
            #if DEBUG
            print("Career insights generation error: \(error)")
            #endif
            state = .failed
        }
    }
}
