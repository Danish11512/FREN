import Foundation
import GRDB

struct Interaction: Codable, FetchableRecord, PersistableRecord, Identifiable, Sendable {
    var id: UUID
    var friendId: UUID
    var channelId: UUID?
    var summary: String
    var kind: InteractionKind
    var occurredAt: Date
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), friendId: UUID, channelId: UUID? = nil,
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

enum InteractionKind: String, Codable, Sendable, CaseIterable {
    case chat
    case call
    case meetup
    case voiceNote = "voice_note"
    case other
}
