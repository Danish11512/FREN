import Foundation
import GRDB

public struct Friend: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    public var id: UUID
    public var name: String
    public var photoPath: String?
    public var notes: String?
    public var sortOrder: Int
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), name: String, photoPath: String? = nil, notes: String? = nil,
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
