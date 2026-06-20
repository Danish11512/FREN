import Foundation

/// Protocol for future platform connectors (Telegram, iMessage, etc.).
/// Each platform adapter conforms to this to fetch friend activity in parallel.
protocol PlatformConnector: Actor {
    associatedtype RawData: Codable, Sendable

    var platform: Platform { get }

    /// Fetch activity since the given cursor (incremental sync).
    func fetchUpdates(since cursor: String?) async throws -> (items: [RawData], nextCursor: String?)

    /// Full refresh (initial sync or reconnect).
    func fetchFullHistory() async throws -> (items: [RawData], cursor: String)

    /// Normalize platform-specific data to the unified Interaction model.
    func normalize(_ raw: RawData, friendId: UUID) throws -> Interaction
}
