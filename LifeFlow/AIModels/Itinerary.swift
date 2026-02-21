//
//  Itinerary.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import Foundation
import FoundationModels

@Generable
struct Itinerary: Equatable {
    @Guide(description: "An exciting name for the trip.")
    let title: String
    
    let description: String
    
    @Guide(description: "A list of day-by-day plans.")
    let days: [DayPlan]
}

@Generable
struct DayPlan: Equatable {
    @Guide(description: "A unique and exciting title for this day plan.")
    let title: String
    let subtitle: String
    let destination: String

    @Guide(description: "Activities that make sense according to the destination. Minimum of 1 and Maximum of 5 Activity items per day.")
    let activities: [Activity]
}

@Generable
struct Activity: Equatable {
    let type: Kind
    let title: String
    let description: String
}

@Generable
enum Kind {
    case sightseeing
    case foodAndDining
    case shopping
    case nightlife
    case movies
    case museums
    case outdoors
    case hotel
    
    var symbolName: String {
        switch self {
        case .sightseeing: "binoculars.fill"
        case .foodAndDining: "fork.knife"
        case .shopping: "bag.fill"
        case .nightlife: "wineglass.fill"
        case .movies: "popcorn.fill"
        case .museums: "building.columns"
        case .outdoors: "tree.fill"
        case .hotel: "bed.double.fill"
        }
    }
}

extension Itinerary {
    static let exampleTripToJapan = Itinerary(
        title: "Onsen Trip to Japan",
        description: "Sushi, hot springs, and ryokan with a toddler!",
        days: [
            DayPlan(
                title: "Sushi and Shopping Near Kawaguchiko",
                subtitle: "Spend your final day enjoying sushi and souvenir shopping.",
                destination: "Kawaguchiko Lake",
                activities: [
                    Activity(
                        type: .foodAndDining,
                        title: "The Restaurant serving Sushi",
                        description: "Visit an authentic sushi restaurant for lunch."
                    ),
                    Activity(
                        type: .shopping,
                        title: "The Plaza",
                        description: "Enjoy souvenir shopping at various shops."
                    ),
                    Activity(
                        type: .sightseeing,
                        title: "The Beautiful Cherry Blossom Park",
                        description: "Admire the beautiful cherry blossom trees in the park."
                    ),
                    Activity(
                        type: .hotel,
                        title: "The Hotel",
                        description:
                            "Spend one final evening in the hotspring before heading home."
                    )
                ]
            )
        ]
    )
}

extension Activity.PartiallyGenerated {
    func toActivity() -> Activity? {
        guard let type = self.type,
              let title = self.title,
              let description = self.description
        else { return nil }
        
        return Activity(type: type, title: title, description: description)
    }
}

extension DayPlan.PartiallyGenerated {
    func toDayPlan() -> DayPlan? {
        guard let title = self.title,
              let subtitle = self.subtitle,
              let destination = self.destination
        else { return nil }
        
        let activities = (self.activities ?? []).compactMap { $0.toActivity() }
        
        return DayPlan(title: title, subtitle: subtitle, destination: destination, activities: activities)
    }
}

extension Itinerary.PartiallyGenerated {
    func toItinerary() -> Itinerary? {
        guard let title = self.title,
              let description = self.description
        else { return nil }
        
        let days = (self.days ?? []).compactMap { $0.toDayPlan() }
        
        return Itinerary(title: title, description: description, days: days)
    }
}
