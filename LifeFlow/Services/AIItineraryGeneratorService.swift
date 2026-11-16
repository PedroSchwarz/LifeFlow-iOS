//
//  ItineraryGeneratorService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 18/02/26.
//

import FoundationModels
import Observation

@Observable
@MainActor
final class AIItineraryGeneratorService {
    let address: String
    
    private let instructions: Instructions
    private var session: LanguageModelSession
    
    private(set) var itinerary: Itinerary.PartiallyGenerated?
    var error: Error?

    init(address: String) {
        self.address = address
        
        let instructions = Instructions {
        """
        Your job is to create an itinerary for the user.
        Each day needs an activity, hotel and restaurant.
        Give it a fun title and description.
        Only generate DayPlan list for the exactly days count: 1 day = 1 DayPlan, 2 days = 2 DayPlan.
        Minimum of 1 and Maximum of 5 Activity items per DayPlan.
        Here is an example of the desired format, but don't copy its content:
        \(Itinerary.exampleTripToJapan)
        """
        }
        
        self.instructions = instructions
        self.session = LanguageModelSession(instructions: instructions)
    }

    func generateItinerary(
        for count: Int,
        hasAccomodation: Bool,
        wantsNightlife: Bool,
        wantsMovies: Bool,
        wantsSightseeing: Bool,
        wantsMuseums: Bool,
        wantsOutdoors: Bool,
        wantsRestaurants: Bool,
        wantsShopping: Bool
    ) async {
        do {
            let prompt = Prompt {
                "Generate a \(count)-\(count > 1 ? "days" : "day") itinerary to \(address)."
                "With the following activity kinds preferences:"
                if hasAccomodation {
                    "User has accomodation, DO NOT suggest hotel."
                } else {
                    "User does NOT have accomodation, suggest hotel."
                }
                if wantsNightlife {
                    "Suggest nightlife options."
                } else {
                    "DO NOT suggest nightlife options."
                }
                if wantsMovies {
                    "Suggest movies."
                } else {
                    "DO NOT suggest movies."
                }
                if wantsSightseeing {
                    "Suggest zoos, aquariums, landmarks."
                } else {
                    "DO NOT suggest zoos, aquariums, landmarks."
                }
                if wantsMuseums {
                    "Suggest museums."
                } else {
                    "DO NOT suggest museums."
                }
                if wantsOutdoors {
                    "Suggest outdoors activities."
                } else {
                    "DO NOT suggest outdoors activities."
                }
                if wantsRestaurants {
                    "Suggest foodAndDining."
                } else {
                    "DO NOT suggest foodAndDining."
                }
                if wantsShopping {
                    "Suggest shopping."
                } else {
                    "DO NOT suggest shopping."
                }
                localeInstructions()
            }
            // Each itinerary is an independent request. Start from a fresh session if the
            // current one already holds a previous itinerary, otherwise the transcript keeps
            // growing across regenerations until it exceeds the context window.
            if session.transcript.count > 1 {
                session = LanguageModelSession(instructions: instructions)
            }
            let stream = session.streamResponse(
                to: prompt,
                generating: Itinerary.self,
                includeSchemaInPrompt: false
            )
            for try await partialResponse in stream {
                self.itinerary = partialResponse.content
            }
        } catch is CancellationError {
            // The sheet was dismissed or the task was cancelled; not a user-facing error.
        } catch {
            self.error = error
        }
    }
    
    func resetItinerary() {
        itinerary = nil
    }

    func prewarmModel() {
        session.prewarm()
    }
}
