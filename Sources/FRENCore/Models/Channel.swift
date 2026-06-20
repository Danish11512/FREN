import Foundation
import GRDB

public struct Channel: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    public var id: UUID
    public var friendId: UUID
    public var platform: Platform
    public var contactId: String
    public var displayName: String?
    public var isPrimary: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), friendId: UUID, platform: Platform, contactId: String,
         displayName: String? = nil, isPrimary: Bool = false,
         createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.friendId = friendId
        self.platform = platform
        self.contactId = contactId
        self.displayName = displayName
        self.isPrimary = isPrimary
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
