import Foundation
import SwiftData

@Model
final class TodoItem {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var reminderEnabled: Bool
    var isRecurring: Bool
    /// Comma-separated HH:mm times for recurring reminders
    var reminderTimes: String
    /// One-time reminder date/time
    var reminderDateTime: Date?
    /// Daily completion target (0 = not a daily task)
    var dailyTarget: Int
    /// Completed count for today
    var todayCompletedCount: Int
    /// Last completed date in yyyy-MM-dd format
    var lastCompletedDate: String
    /// "life" or "work"
    var category: String

    init(
        id: UUID = UUID(),
        title: String = "",
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        reminderEnabled: Bool = false,
        isRecurring: Bool = false,
        reminderTimes: String = "",
        reminderDateTime: Date? = nil,
        dailyTarget: Int = 0,
        todayCompletedCount: Int = 0,
        lastCompletedDate: String = "",
        category: String = "life"
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.reminderEnabled = reminderEnabled
        self.isRecurring = isRecurring
        self.reminderTimes = reminderTimes
        self.reminderDateTime = reminderDateTime
        self.dailyTarget = dailyTarget
        self.todayCompletedCount = todayCompletedCount
        self.lastCompletedDate = lastCompletedDate
        self.category = category
    }
}

// MARK: - Codable for backup
extension TodoItem {
    struct CodableRepresentation: Codable {
        let id: String
        let title: String
        let isCompleted: Bool
        let createdAt: Double
        let reminderEnabled: Bool
        let isRecurring: Bool
        let reminderTimes: String
        let reminderDateTime: Double?
        let dailyTarget: Int
        let todayCompletedCount: Int
        let lastCompletedDate: String
        let category: String
    }

    var codable: CodableRepresentation {
        CodableRepresentation(
            id: id.uuidString,
            title: title,
            isCompleted: isCompleted,
            createdAt: createdAt.timeIntervalSince1970 * 1000,
            reminderEnabled: reminderEnabled,
            isRecurring: isRecurring,
            reminderTimes: reminderTimes,
            reminderDateTime: reminderDateTime.map { $0.timeIntervalSince1970 * 1000 },
            dailyTarget: dailyTarget,
            todayCompletedCount: todayCompletedCount,
            lastCompletedDate: lastCompletedDate,
            category: category
        )
    }

    convenience init(from codable: CodableRepresentation) {
        self.init(
            id: UUID(uuidString: codable.id) ?? UUID(),
            title: codable.title,
            isCompleted: codable.isCompleted,
            createdAt: Date(timeIntervalSince1970: codable.createdAt / 1000),
            reminderEnabled: codable.reminderEnabled,
            isRecurring: codable.isRecurring,
            reminderTimes: codable.reminderTimes,
            reminderDateTime: codable.reminderDateTime.map { Date(timeIntervalSince1970: $0 / 1000) },
            dailyTarget: codable.dailyTarget,
            todayCompletedCount: codable.todayCompletedCount,
            lastCompletedDate: codable.lastCompletedDate,
            category: codable.category
        )
    }
}
