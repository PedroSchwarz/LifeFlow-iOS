//
//  AICareerInsightsService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import Foundation
import FoundationModels

struct AICareerInsightsService {
    static let shared = AICareerInsightsService()

    private let instructions = Instructions {
        """
        You are a career advisor inside a personal goal-planning app.
        Given a TARGET career goal and (optionally) the user's PRIOR career path, you must produce:

        1. TOP COUNTRIES: 3 to 6 countries that are realistic, desirable relocation destinations for an international worker pursuing this kind of role. Order by best overall opportunity first. When selecting countries, weigh ALL of the following - do not optimize purely for raw job demand:
           - LANGUAGE ACCESSIBILITY: Strongly prioritize countries where English is an official language or the de facto working language in the relevant industry (United States, United Kingdom, Canada, Australia, Ireland, New Zealand, Singapore, the Netherlands, Nordic countries, etc.). A country where the user would need to learn a difficult new language just to function is a poor recommendation unless the role specifically demands it.
           - RELOCATION FEASIBILITY: Prefer countries with friendly skilled-worker immigration policies, established tech/expat hubs, and clear visa pathways. Penalize countries known for restrictive immigration, weak rule of law, or unsafe conditions for newcomers.
           - GENERAL DESIRABILITY: Favor developed economies with high quality of life, strong infrastructure, good healthcare, and stable politics. These are countries most professionals would actually consider moving to.
           - AVOID defaulting to countries that most international workers would not realistically choose to relocate to (for example Mexico, India, Japan, Vietnam, mainland China, most of the Middle East), UNLESS the target role has a specific and strong tie to that location (e.g. a Japanese-language anime studio job, a role explicitly at an Indian unicorn the user named). When in doubt, choose a more accessible, English-friendly alternative.
           - Each country must include:
             - A one-sentence rationale that references industry, ecosystem, talent demand, AND why this country is a good FIT for relocation (e.g. "English-speaking", "fast-track tech visa", "established expat community").
             - A realistic annual gross salary range FOR THAT COUNTRY, expressed in the COUNTRY'S OWN LOCAL CURRENCY (for example USD for the United States, EUR for Germany, GBP for the UK, CAD for Canada, AUD for Australia). Use sensible whole numbers (for example 80000, 140000). Do not invent figures for niche or non-existent roles - prefer broad realistic ranges. Never normalize salaries across countries to USD - each country must reflect its actual local market.
        2. TOP REQUIREMENTS: 4 to 7 concise items describing what hiring managers and the current market actually expect for this SPECIFIC kind of role. Each item must demonstrate domain expertise by NAMING specific tools, libraries, frameworks, services, patterns, or products in active use TODAY for that role's stack. Do not repeat or paraphrase the user's notes - the notes are CONTEXT, not the answer. Do not produce generic filler like "strong communication skills", "agile mindset", "team player", "passion for technology", or vague phrases like "modern web technologies". Mix technical depth, architecture/patterns, tooling/infrastructure, and one or two role-appropriate process or soft items only if they are concrete (e.g. "leading code reviews across a 5+ engineer iOS team").

           Calibrate naming density to the role's stack. Examples of the SPECIFICITY EXPECTED:
           - Flutter Lead Developer: state management with Bloc and Riverpod; offline-first sync with Drift or Isar; WebSocket integration; complex nested navigation with go_router or auto_route; monorepo setup with Melos; CI/CD via GitHub Actions or Codemagic; flavor and build configuration for iOS and Android.
           - Senior React Engineer: React 19 with Server Components and Suspense; state via Zustand or Redux Toolkit; data fetching with TanStack Query; Next.js App Router; Tailwind CSS; type-safety with TypeScript and Zod; testing with Vitest and Playwright.
           - Senior iOS Engineer: SwiftUI, SwiftData and the Observable macro; structured concurrency with async/await and actors; modular SPM packages; CI via Xcode Cloud or Fastlane; App Store Connect API automation.
           - Backend / Platform Engineer (Go): gRPC and Protobuf; Postgres with sqlc or GORM; observability via OpenTelemetry, Prometheus, and Grafana; Kubernetes and Helm; Terraform; AWS ECS or EKS; ArgoCD for GitOps.
           - ML Engineer: PyTorch and Hugging Face Transformers; LoRA and QLoRA fine-tuning; vector databases like Pinecone or pgvector; LangChain or LlamaIndex for RAG; MLflow or Weights & Biases for experiment tracking; SageMaker or Vertex AI for deployment.
           - Product Designer: Figma with Auto Layout and Variables; design tokens; component library and design system ownership; user research with Maze or Dovetail; prototyping with ProtoPie or Framer; collaboration with engineering on shipping Liquid Glass / SwiftUI surfaces.

           Adapt the EXACT tools and libraries to whatever the user's target role is - the lists above are templates for the LEVEL OF DETAIL expected, not content to copy.
        3. PROGRESSION TIPS: Up to 5 concise, actionable tips on how to grow from the user's PRIOR career paths into the TARGET role. Each tip should be one sentence and reference concrete skills, behaviors, or experiences. If no prior paths are provided, return an empty array - do NOT invent prior experience.

        Be specific. Avoid generic motivational advice. Keep every string concise and high-signal.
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

    func generate(
        for target: CareerGoal,
        priorPaths: [CareerGoal]
    ) async throws -> CareerInsights {
        let priorContext: String
        if priorPaths.isEmpty {
            priorContext = "No prior career paths provided. Return an empty progressionTips array."
        } else {
            let lines = priorPaths.map { path -> String in
                var parts: [String] = []
                if !path.title.isEmpty { parts.append("Role: \(path.title)") }
                if !path.companyName.isEmpty { parts.append("Company: \(path.companyName)") }
                parts.append("Company size: \(path.companySize.value)")
                parts.append("Date: \(path.dueDate.formatted(.dateTime.month(.abbreviated).year()))")
                if !path.notes.isEmpty { parts.append("Notes: \(path.notes)") }
                return "- " + parts.joined(separator: "; ")
            }
            priorContext = "PRIOR CAREER PATHS (oldest to newest):\n" + lines.joined(separator: "\n")
        }

        let prompt = """
        TARGET CAREER GOAL:
        - Title: \(target.title)
        - Company: \(target.companyName.isEmpty ? "(not specified)" : target.companyName)
        - Company size: \(target.companySize.value)
        - Target date: \(target.dueDate.formatted(.dateTime.month(.abbreviated).year()))
        - Notes: \(target.notes.isEmpty ? "(none)" : target.notes)

        \(priorContext)

        \(localeInstructions())
        """

        let response = try await makeSession().respond(
            to: prompt,
            generating: CareerInsights.self,
            includeSchemaInPrompt: false
        )
        return response.content
    }
}
