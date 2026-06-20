import Foundation
import GRDB

public struct Interaction: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    public var id: UUID
    public var friendId: UUID
    public var channelId: UUID?
    public var summary: String
    public var kind: InteractionKind
    public var occurredAt: Date
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), friendId: UUID, channelId: UUID? = nil,
         summary: String, kind: InteractionKind = .chat, occurredAt: Date = Date(),
         createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.friendId = friendId
        self.channelId = channelId
        self.summary = summary
        self.kind = kind
        self.occurredAt = occurredAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public enum InteractionKind: String, Codable, Sendable, CaseIterable {
    case chat
    case call
    case meetup
    case voiceNote = "voice_note"
    case other
}
