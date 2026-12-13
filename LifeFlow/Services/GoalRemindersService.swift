//
//  GoalRemindersService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 16/11/26.
//

import Foundation
import SwiftData
import UserNotifications

/// Schedules local notifications ahead of each micro goal's target date so users
/// are brought back to their plan at meaningful moments.
struct GoalRemindersService {
    static let shared = GoalRemindersService()

    /// A single goal that can be reminded about.
    struct Reminder {
        let id: UUID
        let title: String
        let dueDate: Date
    }

    private let center = UNUserNotificationCenter.current()
    private let identifierPrefix = "goal-reminder."

    /// iOS keeps at most 64 pending local notifications per app; leave some headroom.
    private let maxPendingReminders = 60

    /// Days before the due date at which a reminder fires (0 = on the day).
    private let reminderOffsets = [30, 0]

    /// Local hour of day at which reminders are delivered.
    private let deliveryHour = 10

    /// Asks for permission only if the user hasn't decided yet.
    @discardableResult
    func requestAuthorizationIfNeeded() async -> Bool {
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    /// Replaces every pending goal reminder with a fresh schedule built from the store.
    /// - Parameter requestPermission: Prompt for notification permission when undetermined.
    ///   Only pass `true` while the app is in the foreground.
    func sync(context: ModelContext, enabled: Bool, requestPermission: Bool) async {
        await removeAll()
        guard enabled else { return }

        let reminders = Self.reminders(in: context)
        guard reminders.isEmpty == false else { return }

        let isAuthorized: Bool
        if requestPermission {
            isAuthorized = await requestAuthorizationIfNeeded()
        } else {
            let status = await center.notificationSettings().authorizationStatus
            isAuthorized = [.authorized, .provisional, .ephemeral].contains(status)
        }
        guard isAuthorized else { return }

        for request in makeRequests(for: reminders) {
            try? await center.add(request)
        }
    }

    /// Removes every pending reminder scheduled by this service.
    func removeAll() async {
        let identifiers = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix(identifierPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    // MARK: - Private

    /// Collects every incomplete micro goal that still has a future target date.
    private static func reminders(in context: ModelContext) -> [Reminder] {
        let now = Date.now
        var reminders: [Reminder] = []

        let places = (try? context.fetch(FetchDescriptor<PlaceGoal>(predicate: #Predicate { $0.dueDate > now }))) ?? []
        reminders += places.map { Reminder(id: $0.id, title: $0.name, dueDate: $0.dueDate) }

        let careers = (try? context.fetch(FetchDescriptor<CareerGoal>(predicate: #Predicate { $0.dueDate > now }))) ?? []
        reminders += careers.map { Reminder(id: $0.id, title: $0.title, dueDate: $0.dueDate) }

        let financials = (try? context.fetch(FetchDescriptor<FinancialGoal>(predicate: #Predicate { $0.dueDate > now }))) ?? []
        reminders += financials.map {
            Reminder(
                id: $0.id,
                title: String(localized: ".reminderFinancialTitle", defaultValue: "Your financial milestone"),
                dueDate: $0.dueDate
            )
        }

        let goods = (try? context.fetch(FetchDescriptor<GoodGoal>(predicate: #Predicate { $0.dueDate > now }))) ?? []
        reminders += goods.map { Reminder(id: $0.id, title: $0.name, dueDate: $0.dueDate) }

        let skills = (try? context.fetch(FetchDescriptor<SkillGoal>(predicate: #Predicate { $0.dueDate > now }))) ?? []
        reminders += skills.map { Reminder(id: $0.id, title: $0.name, dueDate: $0.dueDate) }

        // Skip goals whose Life Goal is already completed.
        let completedGoals = (try? context.fetch(FetchDescriptor<LifeGoal>(predicate: #Predicate { $0.completed }))) ?? []
        var completedIDs = Set<UUID>()
        for goal in completedGoals {
            let linkedIDs: [UUID?] = [goal.place?.id, goal.career?.id, goal.financial?.id]
            completedIDs.formUnion(linkedIDs.compactMap { $0 })
            completedIDs.formUnion(goal.notNullGoods.map(\.id))
            completedIDs.formUnion(goal.notNullSkills.map(\.id))
        }

        return reminders.filter { completedIDs.contains($0.id) == false && $0.title.isEmpty == false }
    }

    private func makeRequests(for reminders: [Reminder]) -> [UNNotificationRequest] {
        let calendar = Calendar.current
        let now = Date.now

        let scheduled: [(date: Date, request: UNNotificationRequest)] = reminders.flatMap { reminder in
            reminderOffsets.compactMap { daysBefore -> (Date, UNNotificationRequest)? in
                guard
                    let day = calendar.date(byAdding: .day, value: -daysBefore, to: reminder.dueDate),
                    let fireDate = calendar.date(bySettingHour: deliveryHour, minute: 0, second: 0, of: day),
                    fireDate > now
                else { return nil }

                let content = UNMutableNotificationContent()
                if daysBefore == 0 {
                    content.title = String(localized: ".reminderDueTodayTitle", defaultValue: "Target date: \(reminder.title)")
                    content.body = String(localized: ".reminderDueTodayBody", defaultValue: "Today is the day you planned for. Open LifeFlow to mark your progress.")
                } else {
                    content.title = String(localized: ".reminderUpcomingTitle", defaultValue: "\(reminder.title) is \(daysBefore) days away")
                    content.body = String(localized: ".reminderUpcomingBody", defaultValue: "Take a moment to review your plan and the next steps.")
                }
                content.sound = .default

                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let identifier = "\(identifierPrefix)\(reminder.id.uuidString).\(daysBefore)"

                return (fireDate, UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            }
        }

        // Keep the soonest reminders when there are more than iOS allows.
        return scheduled
            .sorted { $0.date < $1.date }
            .prefix(maxPendingReminders)
            .map(\.request)
    }
}
