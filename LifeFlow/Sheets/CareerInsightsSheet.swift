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
    @State private var state: GenerationState = .loading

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
        .task {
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
                Task { await generate() }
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
                        ForEach(Array(insights.topCountries.enumerated()), id: \.offset) { _, country in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(country.country)
                                        .font(.headline)
                                    Spacer(minLength: 12)
                                    Text("\(formatted(country.salary.lowAnnual)) – \(formatted(country.salary.highAnnual)) \(country.salary.currency)")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.career)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                }
                                Text(country.reason)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }

                if !insights.topRequirements.isEmpty {
                    section(title: String(localized: ".trendsAndTips", defaultValue: "Trends & Tips"), icon: "chart.line.uptrend.xyaxis") {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(insights.topRequirements.enumerated()), id: \.offset) { _, requirement in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.career)
                                        .font(.subheadline)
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
                            ForEach(Array(insights.progressionTips.enumerated()), id: \.offset) { index, tip in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("\(index + 1).")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.career)
                                    Text(tip)
                                        .font(.subheadline)
                                }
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

            content()
        }
    }

    // MARK: - Helpers

    private func formatted(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    @MainActor
    private func generate() async {
        state = .loading
        do {
            let insights = try await service.generate(for: target, priorPaths: priorPaths)
            state = .loaded(insights)
        } catch {
            #if DEBUG
            print("Career insights generation error: \(error)")
            #endif
            state = .failed
        }
    }
}
