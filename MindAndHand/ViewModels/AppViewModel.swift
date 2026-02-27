import Foundation
import SwiftData
import SwiftUI

@Observable
final class AppViewModel {
    var selectedTab: Int = 0

    // MARK: - Data arrays (refreshed from SwiftData)
    var todos: [TodoItem] = []
    var waterRecords: [WaterRecord] = []
    var debts: [DebtItem] = []
    var mediaItems: [MediaItem] = []

    private var modelContext: ModelContext?

    // MARK: - Date formatter
    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    var todayString: String {
        Self.dateFormatter.string(from: Date())
    }

    // MARK: - Setup
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        refreshAll()
        createDefaultWaterTask()
        checkAndResetDailyTasks()
    }

    // MARK: - Refresh
    func refreshAll() {
        refreshTodos()
        refreshWaterRecords()
        refreshDebts()
        refreshMediaItems()
    }

    func refreshTodos() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<TodoItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        todos = (try? context.fetch(descriptor)) ?? []
    }

    func refreshWaterRecords() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<WaterRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        waterRecords = (try? context.fetch(descriptor)) ?? []
    }

    func refreshDebts() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<DebtItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        debts = (try? context.fetch(descriptor)) ?? []
    }

    func refreshMediaItems() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<MediaItem>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        mediaItems = (try? context.fetch(descriptor)) ?? []
    }

    // MARK: - Default Water Task
    private func createDefaultWaterTask() {
        guard let context = modelContext else { return }
        // Check if water task already exists
        let descriptor = FetchDescriptor<TodoItem>()
        let allTodos = (try? context.fetch(descriptor)) ?? []
        let hasWaterTask = allTodos.contains { $0.title.contains("喝水") && $0.dailyTarget > 0 }

        if !hasWaterTask {
            let waterTask = TodoItem(
                title: "喝水",
                isCompleted: false,
                reminderEnabled: true,
                isRecurring: true,
                reminderTimes: "09:00,10:00,11:00,12:00,14:00,15:00,16:00,17:00",
                dailyTarget: 8,
                todayCompletedCount: 0,
                category: "life"
            )
            context.insert(waterTask)
            try? context.save()
            refreshTodos()

            // Schedule water reminders
            NotificationManager.shared.scheduleWaterReminders(for: waterTask)
        }
    }

    // MARK: - Daily Reset
    func checkAndResetDailyTasks() {
        guard let context = modelContext else { return }
        let today = todayString

        for todo in todos where todo.dailyTarget > 0 {
            if todo.lastCompletedDate != today {
                todo.todayCompletedCount = 0
                todo.isCompleted = false
                todo.lastCompletedDate = today
            }
        }
        try? context.save()
        refreshTodos()
    }

    // MARK: - Todo CRUD
    func addTodo(title: String, category: String, reminderDateTime: Date? = nil) {
        guard let context = modelContext else { return }
        let todo = TodoItem(
            title: title,
            category: category,
            reminderEnabled: reminderDateTime != nil,
            reminderDateTime: reminderDateTime
        )
        context.insert(todo)
        try? context.save()

        if let reminderDate = reminderDateTime {
            NotificationManager.shared.scheduleOneTimeReminder(for: todo, at: reminderDate)
        }

        refreshTodos()
    }

    func toggleTodo(_ todo: TodoItem) {
        guard let context = modelContext else { return }
        let today = todayString

        if todo.dailyTarget > 0 {
            // Daily task (like water): increment count
            if todo.lastCompletedDate != today {
                todo.todayCompletedCount = 0
                todo.lastCompletedDate = today
            }
            todo.todayCompletedCount += 1
            if todo.todayCompletedCount >= todo.dailyTarget {
                todo.isCompleted = true
            }

            // Update water record
            updateWaterRecord(date: today, completedCount: todo.todayCompletedCount, target: todo.dailyTarget)
        } else {
            // Regular task: toggle completion
            todo.isCompleted.toggle()
        }

        try? context.save()
        refreshTodos()
    }

    func deleteTodo(_ todo: TodoItem) {
        guard let context = modelContext else { return }
        if todo.reminderEnabled {
            NotificationManager.shared.cancelReminders(for: todo)
        }
        context.delete(todo)
        try? context.save()
        refreshTodos()
    }

    func resetWater(_ todo: TodoItem) {
        guard let context = modelContext else { return }
        todo.todayCompletedCount = 0
        todo.isCompleted = false
        updateWaterRecord(date: todayString, completedCount: 0, target: todo.dailyTarget)
        try? context.save()
        refreshTodos()
    }

    // MARK: - Water Records
    private func updateWaterRecord(date: String, completedCount: Int, target: Int) {
        guard let context = modelContext else { return }

        var descriptor = FetchDescriptor<WaterRecord>(
            predicate: #Predicate { $0.date == date }
        )
        descriptor.fetchLimit = 1

        if let existing = try? context.fetch(descriptor).first {
            existing.completedCount = completedCount
            existing.target = target
        } else {
            let record = WaterRecord(date: date, completedCount: completedCount, target: target)
            context.insert(record)
        }
        try? context.save()
        refreshWaterRecords()
    }

    // MARK: - Debt CRUD
    func addDebt(category: String, amount: Double, description: String, date: String) {
        guard let context = modelContext else { return }
        let debt = DebtItem(
            category: category,
            amount: amount,
            itemDescription: description,
            date: date
        )
        context.insert(debt)
        try? context.save()
        refreshDebts()
    }

    func deleteDebt(_ debt: DebtItem) {
        guard let context = modelContext else { return }
        context.delete(debt)
        try? context.save()
        refreshDebts()
    }

    func totalDebt(for category: String) -> Double {
        debts.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
    }

    // MARK: - Media CRUD
    func addMedia(type: String, uri: String, title: String, description: String) {
        guard let context = modelContext else { return }
        let item = MediaItem(
            type: type,
            uri: uri,
            title: title,
            desc: description,
            timestamp: Date(),
            date: todayString
        )
        context.insert(item)
        try? context.save()
        refreshMediaItems()
    }

    func deleteMedia(_ media: MediaItem) {
        guard let context = modelContext else { return }
        // Delete local file
        MediaManager.deleteFile(relativePath: media.uri)
        context.delete(media)
        try? context.save()
        refreshMediaItems()
    }

    // MARK: - Water records for calendar/statistics
    func waterRecordsForMonth(year: Int, month: Int) -> [WaterRecord] {
        let prefix = String(format: "%04d-%02d", year, month)
        return waterRecords.filter { $0.date.hasPrefix(prefix) }
    }

    func waterRecord(for date: String) -> WaterRecord? {
        waterRecords.first { $0.date == date }
    }

    // MARK: - Tasks for a specific date
    func tasksForDate(_ date: Date) -> [TodoItem] {
        let cal = Calendar.current
        return todos.filter { todo in
            if let reminderDate = todo.reminderDateTime {
                return cal.isDate(reminderDate, inSameDayAs: date)
            }
            return cal.isDate(todo.createdAt, inSameDayAs: date)
        }
    }

    func hasTasksOnDate(_ date: Date) -> Bool {
        !tasksForDate(date).isEmpty
    }

    // MARK: - Backup/Restore helpers
    func getAllDataForBackup() -> (todos: [TodoItem], waterRecords: [WaterRecord], debts: [DebtItem], mediaItems: [MediaItem]) {
        return (todos, waterRecords, debts, mediaItems)
    }

    func importData(todos: [TodoItem], waterRecords: [WaterRecord], debts: [DebtItem], mediaItems: [MediaItem], replace: Bool) {
        guard let context = modelContext else { return }

        if replace {
            // Delete all existing data
            try? context.delete(model: TodoItem.self)
            try? context.delete(model: WaterRecord.self)
            try? context.delete(model: DebtItem.self)
            try? context.delete(model: MediaItem.self)
        }

        for item in todos { context.insert(item) }
        for item in waterRecords { context.insert(item) }
        for item in debts { context.insert(item) }
        for item in mediaItems { context.insert(item) }

        try? context.save()
        refreshAll()
    }
}
