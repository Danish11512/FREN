import Foundation
import GRDB

struct Friend: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    var id: UUID
    var name: String
    var photoPath: String?
    var notes: String?
    var sortOrder: Int
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), name: String, photoPath: String? = nil, notes: String? = nil,
         sortOrder: Int = 0, createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.photoPath = photoPath
        self.notes = notes
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
