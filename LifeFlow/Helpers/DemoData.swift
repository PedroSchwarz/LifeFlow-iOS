//
//  DemoData.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 16/11/26.
//

#if DEBUG
import Foundation
import SwiftData

/// Debug-only sample content used to capture App Store screenshots and previews.
///
/// Launch with `-LFDemoMode YES` to use an in-memory store (never synced to iCloud),
/// skip authentication and seed the goals below. Set the `LF_DEMO_IMAGES` environment
/// variable to a folder of JPEGs (tokyo, santorini, surf, car, house, guitar, camera)
/// to attach photos.
enum DemoData {
    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: "LFDemoMode")
    }

    /// `-LFSkipAuth YES` opens the real, iCloud-synced store without the
    /// unlock, so screens can be checked with real data on a simulator.
    static var skipsAuthentication: Bool {
        isEnabled || UserDefaults.standard.bool(forKey: "LFSkipAuth")
    }

    /// Screen to open on launch, passed as `-LFDemoRoute <name>`:
    /// `mindmap`, `details`, `micro`, `places`, `career`, `financial`, `goods`, `skills`, `ai`, `settings`.
    static var route: String? {
        skipsAuthentication ? UserDefaults.standard.string(forKey: "LFDemoRoute") : nil
    }

    static let microGoalRoutes: Set<String> = ["micro", "places", "career", "financial", "goods", "skills", "ai"]

    static func seed(into context: ModelContext) {
        let calendar = Calendar.current
        func date(years: Int, months: Int = 0) -> Date {
            calendar.date(byAdding: DateComponents(year: years, month: months), to: .now) ?? .now
        }

        // MARK: Places
        let tokyo = PlaceGoal(
            name: "Tokyo, Japan",
            notes: "Live in Shibuya for at least two years and explore every neighborhood.",
            image: image("tokyo"),
            dueDate: date(years: 2)
        )
        tokyo.mapsAddress = "Shibuya, Tokyo, Japan"

        let santorini = PlaceGoal(
            name: "Santorini, Greece",
            notes: "Two weeks of sunsets in Oia with the family.",
            image: image("santorini"),
            dueDate: date(years: 1)
        )
        santorini.mapsAddress = "Oia, Santorini, Greece"

        let ericeira = PlaceGoal(
            name: "Ericeira, Portugal",
            notes: "Surf season on the Atlantic coast, working remotely.",
            image: image("surf"),
            dueDate: date(years: 3),
            aiGenerated: true
        )
        ericeira.mapsAddress = "Ericeira, Portugal"

        // MARK: Career
        let seniorEngineer = CareerGoal(
            title: "Senior iOS Engineer",
            notes: "Lead the mobile platform team and mentor junior developers.",
            companyName: "Tokyo Tech Studio",
            companySize: .large,
            dueDate: date(years: 2)
        )
        let productLead = CareerGoal(
            title: "Product Design Lead",
            notes: "Own the design system across every product.",
            companyName: "Aegean Labs",
            companySize: .medium,
            dueDate: date(years: 1, months: 6)
        )
        let founder = CareerGoal(
            title: "Founder",
            notes: "Launch an independent app studio.",
            companyName: "Atlantic Apps",
            companySize: .startup,
            dueDate: date(years: 4),
            aiGenerated: true
        )

        // MARK: Financial
        let tokyoMoney = FinancialGoal(
            notes: "Enough runway to relocate comfortably.",
            income: 9_500,
            savings: 40_000,
            investments: 65_000,
            dueDate: date(years: 2)
        )
        let greeceMoney = FinancialGoal(
            notes: "Trip fund plus emergency savings.",
            income: 7_200,
            savings: 18_000,
            investments: 30_000,
            dueDate: date(years: 1)
        )
        let founderMoney = FinancialGoal(
            notes: "Two years of runway before going independent.",
            income: 140_000,
            incomeFrequency: .annual,
            savings: 120_000,
            investments: 250_000,
            dueDate: date(years: 4)
        )

        // MARK: Goods
        let classicCar = GoodGoal(
            name: "Classic Convertible",
            notes: "A restored 1960s roadster for coastal drives.",
            price: 38_000,
            image: image("car"),
            dueDate: date(years: 3)
        )
        let home = GoodGoal(
            name: "Home by the Coast",
            notes: "Three bedrooms, a garden and space for a studio.",
            price: 420_000,
            image: image("house"),
            dueDate: date(years: 4)
        )
        let camera = GoodGoal(
            name: "Mirrorless Camera",
            notes: "Full-frame body and a fast prime lens.",
            price: 2_800,
            image: image("camera"),
            dueDate: date(years: 0, months: 8)
        )

        // MARK: Skills
        let japanese = SkillGoal(
            name: "Japanese (JLPT N2)",
            notes: "Daily practice with a tutor twice a week.",
            expectedOutcome: "Hold business conversations in Japanese.",
            dueDate: date(years: 1, months: 9)
        )
        let surfing = SkillGoal(
            name: "Surfing",
            notes: "Lessons every weekend in summer.",
            expectedOutcome: "Catch green waves on my own.",
            image: image("surf"),
            dueDate: date(years: 2, months: 6),
            aiGenerated: true
        )
        let guitar = SkillGoal(
            name: "Acoustic Guitar",
            notes: "30 minutes a day, one new song a month.",
            expectedOutcome: "Play a full set at an open mic night.",
            image: image("guitar"),
            dueDate: date(years: 1)
        )
        let photography = SkillGoal(
            name: "Travel Photography",
            notes: "Online course plus a photo walk every month.",
            expectedOutcome: "Publish a photo book of my travels.",
            image: image("camera"),
            dueDate: date(years: 1, months: 3)
        )

        [tokyo, santorini, ericeira].forEach(context.insert)
        [seniorEngineer, productLead, founder].forEach(context.insert)
        [tokyoMoney, greeceMoney, founderMoney].forEach(context.insert)
        [classicCar, home, camera].forEach(context.insert)
        [japanese, surfing, guitar, photography].forEach(context.insert)

        // MARK: Life Goals
        context.insert(LifeGoal(
            place: santorini,
            career: productLead,
            financial: greeceMoney,
            skills: [guitar, photography],
            goods: [camera]
        ))
        context.insert(LifeGoal(
            place: tokyo,
            career: seniorEngineer,
            financial: tokyoMoney,
            skills: [japanese]
        ))
        context.insert(LifeGoal(
            place: ericeira,
            career: founder,
            financial: founderMoney,
            skills: [surfing],
            goods: [classicCar, home]
        ))

        try? context.save()
    }

    private static func image(_ name: String) -> Data? {
        guard let folder = ProcessInfo.processInfo.environment["LF_DEMO_IMAGES"] else { return nil }
        return try? Data(contentsOf: URL(filePath: folder).appending(path: "\(name).jpg"))
    }
}
#endif
