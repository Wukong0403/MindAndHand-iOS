import Foundation

struct BackupData: Codable {
    let version: Int
    let backupDate: String
    let todos: [TodoItem.CodableRepresentation]
    let waterRecords: [WaterRecord.CodableRepresentation]
    let debts: [DebtItem.CodableRepresentation]
    let mediaItems: [MediaItem.CodableRepresentation]
}

final class BackupManager {
    static let shared = BackupManager()
    private init() {}

    private var backupDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("backups")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return f
    }

    private var fileDateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd_HHmmss"
        return f
    }

    // MARK: - Export
    func exportData(
        todos: [TodoItem],
        waterRecords: [WaterRecord],
        debts: [DebtItem],
        mediaItems: [MediaItem]
    ) -> Data? {
        let backup = BackupData(
            version: 1,
            backupDate: dateFormatter.string(from: Date()),
            todos: todos.map { $0.codable },
            waterRecords: waterRecords.map { $0.codable },
            debts: debts.map { $0.codable },
            mediaItems: mediaItems.map { $0.codable }
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(backup)
    }

    func exportToFile(
        todos: [TodoItem],
        waterRecords: [WaterRecord],
        debts: [DebtItem],
        mediaItems: [MediaItem]
    ) -> URL? {
        guard let data = exportData(
            todos: todos,
            waterRecords: waterRecords,
            debts: debts,
            mediaItems: mediaItems
        ) else { return nil }

        let fileName = "mindandhand_backup_\(fileDateFormatter.string(from: Date())).json"
        let fileURL = backupDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
            cleanOldBackups(keepCount: 7)
            return fileURL
        } catch {
            print("Export failed: \(error)")
            return nil
        }
    }

    // MARK: - Import
    func importFromData(_ data: Data) -> BackupData? {
        let decoder = JSONDecoder()
        return try? decoder.decode(BackupData.self, from: data)
    }

    func importFromURL(_ url: URL) -> BackupData? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return importFromData(data)
    }

    func convertBackup(_ backup: BackupData) -> (
        todos: [TodoItem],
        waterRecords: [WaterRecord],
        debts: [DebtItem],
        mediaItems: [MediaItem]
    ) {
        return (
            todos: backup.todos.map { TodoItem(from: $0) },
            waterRecords: backup.waterRecords.map { WaterRecord(from: $0) },
            debts: backup.debts.map { DebtItem(from: $0) },
            mediaItems: backup.mediaItems.map { MediaItem(from: $0) }
        )
    }

    // MARK: - Backup List
    func getAllBackups() -> [URL] {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: backupDirectory,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: .skipsHiddenFiles
        ) else { return [] }

        return files
            .filter { $0.pathExtension == "json" }
            .sorted { url1, url2 in
                let date1 = (try? url1.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                let date2 = (try? url2.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                return date1 > date2
            }
    }

    // MARK: - Cleanup
    func cleanOldBackups(keepCount: Int = 7) {
        let backups = getAllBackups()
        guard backups.count > keepCount else { return }

        let toDelete = backups.dropFirst(keepCount)
        let fm = FileManager.default
        for url in toDelete {
            try? fm.removeItem(at: url)
        }
    }
}
