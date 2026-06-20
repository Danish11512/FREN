import Foundation
import GRDB

struct LifeContext: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    var id: UUID
    var friendId: UUID
    var content: String
    var category: LifeContextCategory
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), friendId: UUID, content: String,
         category: LifeContextCategory = .other, isActive: Bool = true,
         createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.friendId = friendId
        self.content = content
        self.category = category
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum LifeContextCategory: String, Codable, Sendable, CaseIterable {
    case work
    case personal
    case health
    case travel
    case milestone
    case other
}
