import Foundation
import SwiftData

@Model
final class MediaItem {
    var id: UUID
    /// "image" or "video"
    var type: String
    /// File URI/path relative to app documents
    var uri: String
    var title: String
    var desc: String
    var timestamp: Date
    /// yyyy-MM-dd format
    var date: String

    init(
        id: UUID = UUID(),
        type: String = "image",
        uri: String = "",
        title: String = "",
        desc: String = "",
        timestamp: Date = Date(),
        date: String = ""
    ) {
        self.id = id
        self.type = type
        self.uri = uri
        self.title = title
        self.desc = desc
        self.timestamp = timestamp
        self.date = date
    }
}

// MARK: - Codable for backup
extension MediaItem {
    struct CodableRepresentation: Codable {
        let id: String
        let type: String
        let uri: String
        let title: String
        let description: String
        let timestamp: Double
        let date: String
    }

    var codable: CodableRepresentation {
        CodableRepresentation(
            id: id.uuidString,
            type: type,
            uri: uri,
            title: title,
            description: desc,
            timestamp: timestamp.timeIntervalSince1970 * 1000,
            date: date
        )
    }

    convenience init(from codable: CodableRepresentation) {
        self.init(
            id: UUID(uuidString: codable.id) ?? UUID(),
            type: codable.type,
            uri: codable.uri,
            title: codable.title,
            desc: codable.description,
            timestamp: Date(timeIntervalSince1970: codable.timestamp / 1000),
            date: codable.date
        )
    }
}
