//
//  LifeGoalInsights.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import Foundation
import FoundationModels

@Generable
struct LifeGoalInsights {
    @Guide(description: "Overall plan coherence score 0-100. Use the FULL range per the rubric in the instructions - do not default to 70-80.")
    let overallScore: Int

    @Guide(description: "One-sentence honest headline of the plan's coherence. Direct and concrete, not a pep talk.")
    let summary: String

    let dimensionScores: DimensionScores

    @Guide(description: "4 to 8 specific observations about how the linked goals interact. Mix strengths, concerns, and blockers - do not return only positives or only negatives. Reference the user's specific goals by name.")
    let findings: [Finding]

    @Guide(description: "Year-estimate to afford each linked asset given salary, local taxes, cost of living, and a ~30% savings rate. Empty array if no assets are in the plan.")
    let assetTimelines: [AssetTimeline]

    @Guide(description: "Up to 4 HARD incompatibilities between linked goals. Empty array if there are none - do not invent.")
    let conflicts: [String]

    @Guide(description: "Up to 4 micro-goals the user should ADD to make the plan realistic (e.g. a missing language skill, a financial buffer). Empty array if the plan is complete.")
    let missingGoals: [String]

    @Guide(description: "Up to 5 prioritized, concrete, named next actions to improve the plan. Most impactful first. NO generic motivation like 'stay focused' or 'believe in yourself'.")
    let recommendations: [String]

    @Guide(description: "Assumptions made when input was incomplete (assumed seniority, tax rate, market price, etc). Empty array if no significant assumptions were needed.")
    let assumptions: [String]
}

@Generable
struct DimensionScores {
    @Guide(description: "0-100: how well the role's industry matches the chosen location.")
    let careerFit: Int
    @Guide(description: "0-100: relocation feasibility for an international worker - visa, language accessibility, safety, quality of life.")
    let locationFit: Int
    @Guide(description: "0-100: salary realism for this role and seniority in this specific country.")
    let financialFit: Int
    @Guide(description: "0-100: whether the planned assets are affordable on the planned income in that local market.")
    let assetAffordability: Int
    @Guide(description: "0-100: whether listed skills cover what the target role and salary actually require. Lower hard when critical skills are missing.")
    let skillReadiness: Int
}

@Generable
struct Finding {
    let dimension: FindingDimension
    let severity: FindingSeverity
    @Guide(description: "One concrete sentence. Reference the user's specific goals by name, not abstract categories.")
    let message: String
}

@Generable
enum FindingDimension {
    case career
    case location
    case financial
    case assets
    case skills
    case crossCutting
}

@Generable
enum FindingSeverity {
    case strength
    case neutral
    case concern
    case blocker
}

@Generable
struct AssetTimeline {
    @Guide(description: "Asset name as the user wrote it.")
    let assetName: String
    @Guide(description: "Estimated whole years to afford the asset.")
    let estimatedYears: Int
    @Guide(description: "One sentence showing the math: net income after local taxes, cost of living, ~30% savings rate, local price reality.")
    let reasoning: String
}
