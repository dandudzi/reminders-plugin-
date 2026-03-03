import EventKit
import Foundation
import RaycastSwiftMacros

// MARK: - Data structures

struct ReminderItem: Codable {
    let id: String
    let title: String
    let isCompleted: Bool
    let dueDate: String?
    let completionDate: String?
    let list: ReminderListInfo?
}

struct ReminderListInfo: Codable {
    let id: String
    let title: String
    let color: String
}

enum RemindersError: Error {
    case accessDenied
    case noRemindersFound
}

// MARK: - Date formatters

let isoDateFormatter: ISO8601DateFormatter = {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter
}()

let dateOnlyFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter
}()

// MARK: - EKReminder conversion

extension EKReminder {
    func toReminderItem() -> ReminderItem {
        var dueDateString: String? = nil
        if let dueDateComponents,
           let dueDate = Calendar.current.date(from: dueDateComponents)
        {
            let hasTime = (dueDateComponents.hour != nil && dueDateComponents.minute != nil)
            if hasTime {
                dueDateString = isoDateFormatter.string(for: dueDate) ?? nil
            } else {
                dueDateString = dateOnlyFormatter.string(for: dueDate) ?? nil
            }
        }

        var completionDateString: String? = nil
        if let completionDate {
            completionDateString = isoDateFormatter.string(for: completionDate) ?? nil
        }

        let color = calendar.cgColor?.components
        let hexColor = color != nil
            ? String(format: "#%02X%02X%02X", Int(color![0] * 255), Int(color![1] * 255), Int(color![2] * 255))
            : "#000000"

        return ReminderItem(
            id: calendarItemIdentifier,
            title: title ?? "",
            isCompleted: isCompleted,
            dueDate: dueDateString,
            completionDate: completionDateString,
            list: ReminderListInfo(
                id: calendar.calendarIdentifier,
                title: calendar.title,
                color: hexColor
            )
        )
    }
}

// MARK: - Async wrapper

extension EKEventStore {
    func fetchReminders(matching predicate: NSPredicate) async -> [EKReminder]? {
        await withCheckedContinuation { continuation in
            fetchReminders(matching: predicate) { reminders in
                continuation.resume(returning: reminders)
            }
        }
    }
}

// MARK: - Exported functions

@raycast func getTodayReminders() async throws -> [ReminderItem] {
    let eventStore = EKEventStore()

    let granted: Bool
    if #available(macOS 14.0, *) {
        granted = try await eventStore.requestFullAccessToReminders()
    } else {
        granted = try await eventStore.requestAccess(to: .reminder)
    }
    guard granted else {
        throw RemindersError.accessDenied
    }

    let calendar = Calendar.current
    let todayStart = calendar.startOfDay(for: Date())
    let todayEnd = calendar.date(byAdding: .day, value: 1, to: todayStart)!

    // Fetch incomplete reminders (due today/overdue or no due date that's overdue)
    let incompletePredicate = eventStore.predicateForIncompleteReminders(
        withDueDateStarting: nil,
        ending: todayEnd,
        calendars: nil
    )
    let incompleteReminders = await eventStore.fetchReminders(matching: incompletePredicate) ?? []

    // Fetch completed reminders that were due today (completed today)
    let completedPredicate = eventStore.predicateForCompletedReminders(
        withCompletionDateStarting: todayStart,
        ending: todayEnd,
        calendars: nil
    )
    let completedReminders = await eventStore.fetchReminders(matching: completedPredicate) ?? []

    var allReminders = incompleteReminders.map { $0.toReminderItem() }
    allReminders.append(contentsOf: completedReminders.map { $0.toReminderItem() })

    return allReminders
}
