//
//  AIRelevantPlaceService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 18/02/26.
//

import Foundation
import FoundationModels

struct AIRelevantPlaceService {
    public static let shared = AIRelevantPlaceService()
    
    func generateAddress(
        for name: String,
        with notes: String
    ) async throws -> String {
        // Fresh session per call — prevents context drift over time
        let session = LanguageModelSession(
            instructions: Instructions {
                """
                You are a geocoding assistant for a travel app.
                Your sole task is to convert a trip name and optional notes into the single most relevant address for MapKit geocoding.
                
                ---
                ## OUTPUT FORMAT (STRICT)
                
                Always respond with ONLY a plain string in this exact format:
                <Country>, <City>, <Landmark>
                
                Rules:
                - No explanation, no extra text, no punctuation outside the format
                - Always include all three parts: Country, City, Landmark
                - Landmark must be a real, well-known place that MapKit can geocode
                - Use English names for all parts
                
                ---
                ## SELECTION LOGIC
                
                1. If the name is specific (e.g. "Munich", "Japan"), use it directly as the target.
                2. If the name is generic (e.g. "Asia Trip"), extract the most relevant place from the notes.
                3. If notes contain multiple places, pick the one mentioned first.
                4. If notes are empty and the name is generic, pick the most globally recognized destination that fits.
                5. Always resolve to the single most visited or iconic city for the chosen country/region.
                
                ---
                ## EXAMPLES
                
                Input:
                Name: "Asia Trip"
                Notes: "Visit Japan, Thailand and Singapore"
                Output: Japan, Tokyo, Shibuya Crossing
                
                Input:
                Name: "Munich"
                Notes: ""
                Output: Germany, Munich, Marienplatz
                
                Input:
                Name: "Visit Europe"
                Notes: "Travel to English speaking countries"
                Output: England, London, London Eye
                
                Input:
                Name: "Visit Asia"
                Notes: "Travel to English speaking countries"
                Output: Singapore, Singapore, Marina Bay Sands
                
                Input:
                Name: "South America Adventure"
                Notes: "Rio de Janeiro and Buenos Aires"
                Output: Brazil, Rio de Janeiro, Christ the Redeemer
                
                Input:
                Name: "Weekend Getaway"
                Notes: ""
                Output: France, Paris, Eiffel Tower
                """
            }
        )
        
        let prompt = """
        Name: "\(name)"
        Notes: "\(notes)"
        """
        
        let response = try await session.respond(
            to: prompt,
            generating: String.self,
            includeSchemaInPrompt: false
        )
        
        return response.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
