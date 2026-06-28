//
//  CareerInsights.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 28/06/26.
//

import Foundation
import FoundationModels

@Generable
struct CareerInsights {
    @Guide(description: "3 to 6 top countries that are realistic, desirable relocation destinations for an international worker pursuing this role. Weigh language accessibility (English-speaking strongly preferred), relocation feasibility, immigration friendliness, and general quality of life - not just raw job demand. Each country includes its own local salary range. Ordered best overall first.")
    let topCountries: [CountryInsight]

    @Guide(description: "4 to 7 highly specific, domain-tailored requirements for this exact role. Each must NAME concrete tools, libraries, frameworks, services, or patterns in active use today (for example 'state management with Bloc and Riverpod' for Flutter, 'CI/CD via GitHub Actions or Codemagic', 'gRPC with Protobuf' for backend). Do not paraphrase the user's notes. No generic filler like 'strong communication' or 'team player'. One concise sentence each.")
    let topRequirements: [String]

    @Guide(description: "Up to 5 actionable tips to progress from the user's prior career paths into the target role. Return an empty array if no prior paths were provided.")
    let progressionTips: [String]
}

@Generable
struct CountryInsight {
    @Guide(description: "Country name in English.")
    let country: String

    @Guide(description: "Why this country has strong opportunity for this kind of role. One concise sentence.")
    let reason: String

    @Guide(description: "Typical annual gross salary range for this role in this country, expressed in the country's local currency.")
    let salary: SalaryEstimate
}

@Generable
struct SalaryEstimate {
    @Guide(description: "Lower bound of typical annual gross salary in the country's local currency. Whole number, no formatting.")
    let lowAnnual: Int

    @Guide(description: "Upper bound of typical annual gross salary in the country's local currency. Whole number, no formatting.")
    let highAnnual: Int

    @Guide(description: "ISO 4217 currency code matching the country (e.g. JPY for Japan, EUR for Germany, GBP for the UK, USD for the United States).")
    let currency: String
}
