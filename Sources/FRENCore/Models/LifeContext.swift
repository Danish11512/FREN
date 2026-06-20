import Foundation
import GRDB

public struct LifeContext: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    public var id: UUID
    public var friendId: UUID
    public var content: String
    public var category: LifeContextCategory
    public var isActive: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), friendId: UUID, content: String,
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

public enum LifeContextCategory: String, Codable, Sendable, CaseIterable {
    case work
    case personal
    case health
    case travel
    case milestone
    case other
}
