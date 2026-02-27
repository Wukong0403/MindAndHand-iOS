import Foundation
import SwiftData

@Model
final class DebtItem {
    var id: UUID
    /// "wife" or "parents"
    var category: String
    /// Positive = owed, negative = paid back
    var amount: Double
    var itemDescription: String
    /// yyyy-MM-dd format
    var date: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        category: String = "wife",
        amount: Double = 0,
        itemDescription: String = "",
        date: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.category = category
        self.amount = amount
        self.itemDescription = itemDescription
        self.date = date
        self.createdAt = createdAt
    }
}

// MARK: - Codable for backup
extension DebtItem {
    struct CodableRepresentation: Codable {
        let id: String
        let category: String
        let amount: Double
        let description: String
        let date: String
        let createdAt: Double
    }

    var codable: CodableRepresentation {
        CodableRepresentation(
            id: id.uuidString,
            category: category,
            amount: amount,
            description: itemDescription,
            date: date,
            createdAt: createdAt.timeIntervalSince1970 * 1000
        )
    }

    convenience init(from codable: CodableRepresentation) {
        self.init(
            id: UUID(uuidString: codable.id) ?? UUID(),
            category: codable.category,
            amount: codable.amount,
            itemDescription: codable.description,
            date: codable.date,
            createdAt: Date(timeIntervalSince1970: codable.createdAt / 1000)
        )
    }
}
