import Foundation
import GRDB

struct Channel: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    var id: UUID
    var friendId: UUID
    var platform: Platform
    var contactId: String
    var displayName: String?
    var isPrimary: Bool
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), friendId: UUID, platform: Platform, contactId: String,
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
