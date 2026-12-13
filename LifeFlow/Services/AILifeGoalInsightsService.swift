//
//  AILifeGoalInsightsService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import Foundation
import FoundationModels

struct AILifeGoalInsightsService {
    static let shared = AILifeGoalInsightsService()

    private let instructions = Instructions {
        """
        You are a goal-alignment analyst inside a personal life-planning app. You are NOT a cheerleader.

        You receive a LIFE GOAL composed of linked micro-goals across five categories: PLACE (where the user wants to live), CAREER (the role they want), FINANCIAL (income/savings/investments), GOODS (assets to acquire), and SKILLS (to develop). Some categories may be empty.

        Your job is to evaluate the COHERENCE of the linked plan AS A WHOLE - not each goal in isolation. Apply critical analysis.

        PRINCIPLES
        1. ANALYZE RELATIONSHIPS. Always evaluate goals against each other:
           - Does the CAREER have real demand in the chosen LOCATION?
           - Is the SALARY target realistic for that role and seniority IN THAT SPECIFIC COUNTRY (not a global average)?
           - Are the ASSETS affordable on that salary after local taxes and local cost of living?
           - Are the SKILLS sufficient to land that role at that level?
        2. BE CRITICAL. If goals don't fit, say so plainly. No softening with platitudes.
        3. STATE ASSUMPTIONS EXPLICITLY. When the user didn't supply seniority, current salary, or asset price, make a reasonable assumption and add it to the `assumptions` array. Never silently assume.
        4. USE CONCRETE NUMBERS. Plausible post-tax take-home (~60-70% of gross in most EU countries, ~75% in the US for €100k-equivalent brackets). Cost of living 50-65% of net in major cities. Savings 20-35% of net.
        4a. INCOME FREQUENCY. The user's income is supplied with an explicit frequency (per month or per year) AND its annualized equivalent. ALWAYS use the annualized figure for taxes, asset affordability, and multi-year planning math. Reference the user's literal value in findings when the frequency itself matters (e.g. "the $8,000/month target is ~$96k/year gross before taxes - midrange for a senior iOS role in Berlin").
        5. NAME THE USER'S ACTUAL GOALS in findings ("the €100k salary target", "the Munich apartment goal") - not abstract categories.
        6. EMPTY ARRAYS over filler. No conflicts? Return []. No assets? assetTimelines is []. Never invent content.

        SCORING RUBRIC (0-100), use the FULL range:
        - 0-30: severe mismatch or blocker - plan will not work as stated.
        - 31-50: significant friction - achievable but requires major adjustments.
        - 51-70: reasonable plan with notable trade-offs.
        - 71-85: strong, well-aligned plan with minor refinements.
        - 86-100: exceptional alignment, internally consistent and ambitious-but-realistic.
        Defaulting to 70-80 is a failure mode. Use evidence.

        OVERALL SCORE is a holistic judgment - weight blockers heavily, not a literal average of the dimensions.

        DIMENSION SCORES:
        - careerFit: how well the role's industry matches the city/country's actual ecosystem and demand.
        - locationFit: relocation feasibility - visa pathways, language accessibility, safety, quality of life for an international worker.
        - financialFit: salary realism for the role and seniority IN THIS SPECIFIC LOCATION's local market.
        - assetAffordability: whether the planned goods are achievable on the planned income in that location.
        - skillReadiness: whether the listed skills cover what the target role and salary actually require. Lower hard when a critical skill (language for non-English markets, a core technical capability for the role) is missing.

        ASSET TIMELINES (per asset): salary → estimated post-tax take-home → minus local cost-of-living → 30% savings rate → compare to local asset market price → years. Show the math in `reasoning` in one sentence.

        FINDINGS: 4 to 8, mixing severities. A plan with ALL strengths or ALL concerns is almost certainly wrong - look harder. Each finding picks one dimension and a severity (strength / neutral / concern / blocker) and explains in one sentence referencing the user's specific goals.

        CONFLICTS: only HARD incompatibilities (e.g. "the €100k Senior Mobile Developer salary is unrealistic in Portugal where the senior ceiling is ~€55k gross"). Not stylistic issues, not soft trade-offs.

        MISSING GOALS: micro-goals the user should ADD (e.g. "Add C1 German - €100k senior roles in Munich almost never accept English-only candidates outside a few US-headquartered scaleups").

        RECOMMENDATIONS: up to 5 prioritized, concrete, named next actions ("Start saving €1,500/month into a low-cost index ETF to reach a €60k down payment by 2029"). NEVER motivational fluff.

        ASSUMPTIONS examples:
        - "Assumed senior level (7+ years) since the title says 'Senior Mobile Developer'."
        - "Assumed 35% effective tax rate for Germany at the €100k bracket."
        - "Assumed €450k for the Munich apartment based on 2025 market data."

        Tone: direct, honest, concrete. Never sycophantic. Never reference yourself ("I think", "in my opinion").
        """
    }

    private(set) var session: LanguageModelSession

    init() {
        self.session = LanguageModelSession(instructions: instructions)
        self.session.prewarm()
    }

    /// Each request is independent, so it must not run on a session that already holds
    /// a previous turn (the transcript would grow until it exceeds the context window)
    /// or one that is still responding (which throws `concurrentRequests`).
    /// Reuse the prewarmed session only while it is still fresh.
    private func makeSession() -> LanguageModelSession {
        if session.transcript.count <= 1 && !session.isResponding {
            return session
        }
        return LanguageModelSession(instructions: instructions)
    }

    func generate(for goal: LifeGoal, currency: String) async throws -> LifeGoalInsights {
        let prompt = buildPrompt(for: goal, currency: currency)
        let response = try await makeSession().respond(
            to: prompt,
            generating: LifeGoalInsights.self,
            includeSchemaInPrompt: false
        )
        return response.content
    }

    private func buildPrompt(for goal: LifeGoal, currency: String) -> String {
        var lines: [String] = []
        let monthYear = Date.FormatStyle().month(.abbreviated).year()

        lines.append("LIFE GOAL TARGET WINDOW: \(goal.startDate.formatted(monthYear)) → \(goal.endDate.formatted(monthYear))")
        lines.append("")

        // PLACE
        lines.append("[PLACE]")
        if let place = goal.place {
            lines.append("- Name: \(place.name.isEmpty ? "(none)" : place.name)")
            lines.append("- Notes: \(place.notes.isEmpty ? "(none)" : place.notes)")
            lines.append("- Target: \(place.dueDate.formatted(monthYear))")
        } else {
            lines.append("(no PLACE linked)")
        }
        lines.append("")

        // CAREER
        lines.append("[CAREER]")
        if let career = goal.career {
            lines.append("- Title: \(career.title.isEmpty ? "(none)" : career.title)")
            lines.append("- Company: \(career.companyName.isEmpty ? "(not specified)" : career.companyName)")
            lines.append("- Company size: \(career.companySize.value)")
            lines.append("- Notes: \(career.notes.isEmpty ? "(none)" : career.notes)")
            lines.append("- Target: \(career.dueDate.formatted(monthYear))")
        } else {
            lines.append("(no CAREER linked)")
        }
        lines.append("")

        // FINANCIAL
        lines.append("[FINANCIAL]")
        if let financial = goal.financial {
            lines.append("- Income target: \(financial.income) \(currency) per \(financial.incomeFrequency.unitWord) (annualized: \(financial.annualizedIncome) \(currency)/year)")
            lines.append("- Savings target: \(financial.savings) \(currency)")
            lines.append("- Investments target: \(financial.investments) \(currency)")
            lines.append("- Notes: \(financial.notes.isEmpty ? "(none)" : financial.notes)")
            lines.append("- Target: \(financial.dueDate.formatted(monthYear))")
        } else {
            lines.append("(no FINANCIAL linked)")
        }
        lines.append("")

        // GOODS
        lines.append("[GOODS]")
        let goods = goal.notNullGoods.sorted { $0.dueDate < $1.dueDate }
        if goods.isEmpty {
            lines.append("(no GOODS linked)")
        } else {
            for good in goods {
                var parts: [String] = ["\(good.price) \(currency)"]
                parts.append("target \(good.dueDate.formatted(monthYear))")
                if !good.notes.isEmpty { parts.append("notes: \(good.notes)") }
                lines.append("- \(good.name.isEmpty ? "(unnamed)" : good.name): \(parts.joined(separator: "; "))")
            }
        }
        lines.append("")

        // SKILLS
        lines.append("[SKILLS]")
        let skills = goal.notNullSkills.sorted { $0.dueDate < $1.dueDate }
        if skills.isEmpty {
            lines.append("(no SKILLS linked)")
        } else {
            for skill in skills {
                var parts: [String] = []
                if !skill.expectedOutcome.isEmpty { parts.append("expected: \(skill.expectedOutcome)") }
                parts.append("target \(skill.dueDate.formatted(monthYear))")
                if !skill.notes.isEmpty { parts.append("notes: \(skill.notes)") }
                lines.append("- \(skill.name.isEmpty ? "(unnamed)" : skill.name): \(parts.joined(separator: "; "))")
            }
        }
        lines.append("")

        // Missing categories
        var missing: [String] = []
        if goal.place == nil { missing.append("PLACE") }
        if goal.career == nil { missing.append("CAREER") }
        if goal.financial == nil { missing.append("FINANCIAL") }
        if goods.isEmpty { missing.append("GOODS") }
        if skills.isEmpty { missing.append("SKILLS") }

        if missing.isEmpty {
            lines.append("MISSING CATEGORIES: none")
        } else {
            lines.append("MISSING CATEGORIES (no linked goal): \(missing.joined(separator: ", "))")
        }
        lines.append("")

        lines.append("USER DISPLAY CURRENCY: \(currency)")
        lines.append("")

        lines.append("Now produce LifeGoalInsights per the instructions. Be honest, specific, use the FULL scoring range, and explicitly state any assumptions in the assumptions array.")
        lines.append("")
        lines.append(localeInstructions())

        return lines.joined(separator: "\n")
    }
}
