import Foundation
import SwiftData

@Model
final class WaterRecord {
    /// Primary key: yyyy-MM-dd format
    @Attribute(.unique) var date: String
    var completedCount: Int
    var target: Int

    init(date: String = "", completedCount: Int = 0, target: Int = 8) {
        self.date = date
        self.completedCount = completedCount
        self.target = target
    }
}

// MARK: - Codable for backup
extension WaterRecord {
    struct CodableRepresentation: Codable {
        let date: String
        let completedCount: Int
        let target: Int
    }

    var codable: CodableRepresentation {
        CodableRepresentation(
            date: date,
            completedCount: completedCount,
            target: target
        )
    }

    convenience init(from codable: CodableRepresentation) {
        self.init(
            date: codable.date,
            completedCount: codable.completedCount,
            target: codable.target
        )
    }
}
