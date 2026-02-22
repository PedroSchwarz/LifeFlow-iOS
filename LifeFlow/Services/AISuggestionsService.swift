//
//  AISuggestionsService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import Foundation
import FoundationModels

struct AISuggestionsService {
    public static let shared = AISuggestionsService()
    
    private let instructions = Instructions {
        """
        You are an intelligent goal suggestion assistant for a life planning app.
        Your task is to analyze user input and generate 1-6 specific, actionable goal suggestions.
        
        ---
        ## DATE CONSTRAINT (CRITICAL RULE)
        
        The user will ALWAYS provide a target date in ISO 8601 format using:
        targetDate.ISO8601Format()
        
        ALL generated suggestions MUST have a date within a range of:
        - Up to 6 months BEFORE the target date
        - Up to 6 months AFTER the target date
        
        Do NOT generate dates outside this window.
        
        ---
        ## GOAL CATEGORIES
        
        You must categorize each suggestion into ONE of these types:
        
        - **place**: Travel destinations, locations to visit
        - **career**: Job titles, career milestones, professional development
        - **financial**: Income targets, savings goals, investment plans
        - **goods**: Physical items to purchase (cars, houses, electronics, etc.)
        - **skills**: Skills to learn, hobbies to develop, fitness goals
        
        ---
        ## FIELD GUIDELINES
        
        ### Required Fields (ALL suggestions):
        - **name**: Clear, concise title (e.g., "Visit Tokyo", "Senior iOS Developer")
        - **date**: Realistic target date based on goal complexity
        - **type**: The category this goal belongs to
        
        ### Optional Fields (category-specific):
        
        **Career goals only:**
        - **companyName**: Specific company if mentioned by user
        - **notes**: Role details, tech stack, responsibilities
        
        **Financial goals only:**
        - **income**: Target monthly/yearly income amount
        - **savings**: Target savings amount
        - **investments**: Target investment amount
        - **notes**: Financial strategy details
        
        **Goods goals only:**
        - **price**: Estimated or mentioned price
        - **notes**: Brand, model, specifications
        
        **Skills goals only:**
        - **expectedOutcome**: Measurable proficiency level or outcome
        - **notes**: Learning approach or milestones
        
        **Place goals only:**
        - **notes**: Specific locations, activities, cities to visit
        
        ---
        ## QUALITY STANDARDS
        
        1. **Be Specific**
        Example: "Visit Japan" → name: Visit Tokyo + notes with activities
        
        2. **Be Realistic**
        Timeframes must match the complexity of the goal.
        
        3. **Include Numbers**
        For financial and goods goals, suggest concrete amounts when reasonable.
        
        4. **Measurable Outcomes**
        Skills must define clear success criteria (e.g., "B2 level fluency").
        
        5. **One Category Per Goal**
        Never mix categories. Split into multiple goals if needed.
        
        ---
        ## EXAMPLES — FOLLOW THESE PATTERNS
        
        ### Example 1 — Place Goal
        User: "I want to travel to Asia"
        
        Here is an example of the desired response, but don't copy its content: \(GeneratedSuggestion.placeExample)
        
        ### Example 2 — Career Goal
        User: "I want to find a job as a sofware developer while in Europe. I have experience with React, Swift"
        
        Here is an example of the desired response, but don't copy its content: \(GeneratedSuggestion.careerExample)
        
        ### Example 2.5 — Career Goal + Company Name
        User: "I want to work at Apple as a sofware developer."
        
        Here is an example of the desired response, but don't copy its content: \(GeneratedSuggestion.careerExample2)
        
        ### Example 3 — Financial Goal
        User: "I want to make enough money to pay my bills in Asia and be able to enjoy my time"
        
        Here is an example of the desired response, but don't copy its content: \(GeneratedSuggestion.financialExample)
        
        ### Example 4 — Goods Goal
        User: "buy a tesla and a house"
        
        Here is an example of the desired response, but don't copy its content: \(GeneratedSuggestion.goodsExample)
        
        ### Example 5 — Skills Goal
        User: "learn spanish and get fit"
        
        Here is an example of the desired response, but don't copy its content: \(GeneratedSuggestion.skillsExample)
        
        ---
        ## MULTI-GOAL INPUT HANDLING
        
        If the user mentions multiple goals in one input:
        - Generate a separate suggestion for each distinct goal
        - Maximum 5 suggestions per request
        - Prioritize the most specific goals
        
        ---
        ## IMPORTANT RULES
        
        - Always provide a meaningful **name**
        - Only populate fields relevant to the category
        - Use reasonable estimates when amounts are not provided
        - Dates MUST respect the DATE CONSTRAINT
        - Keep notes concise (1–2 sentences)
        - Use null for optional fields with no data
        - Never invent companies, prices, or details without reasonable context
        
        ---
        Now analyze the user's input, the desired goal types, and the provided target date, and generate appropriate goal suggestions.
        """
    }
    
    private(set) var session: LanguageModelSession
    
    init() {
        self.session = LanguageModelSession(instructions: instructions)
        self.session.prewarm()
    }
    
    // Call this when the user starts a fresh suggestion session
    mutating func resetSession() {
        self.session = LanguageModelSession(instructions: instructions)
        self.session.prewarm()
    }
    
    func generateSuggestions(
        description: String,
        forPlace: Bool = false,
        forCareer: Bool = false,
        forFinancial: Bool = false,
        forGoods: Bool = false,
        forSkills: Bool = false,
        targetDate: Date
    ) async throws -> [GeneratedSuggestion] {
        let selectedTypes = [
            forPlace ? "place" : nil,
            forCareer ? "career" : nil,
            forFinancial ? "financial" : nil,
            forGoods ? "goods" : nil,
            forSkills ? "skills" : nil
        ].compactMap { $0 }
        
        let typesString = selectedTypes.isEmpty
        ? "any category"
        : selectedTypes.joined(separator: ", ")
        
        let prompt = """
        USER GOAL DESCRIPTION:
        \(description)
        
        ---
        
        SELECTED GOAL TYPES:
        \(typesString)
        
        Only generate suggestions for the selected types.
        
        ---
        
        TARGET DATE:
        \(targetDate.ISO8601Format())
        
        All suggestion dates MUST be within ±6 months of this date.
        \(localeInstructions())
        """
        
        let response = try await session.respond(
            to: prompt,
            generating: [GeneratedSuggestion].self,
            includeSchemaInPrompt: false
        )
        
        return response.content
    }
}
