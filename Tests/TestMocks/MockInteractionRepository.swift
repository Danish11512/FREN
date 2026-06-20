import Foundation
@testable import FRENCore

final class MockInteractionRepository: @unchecked Sendable, InteractionRepositoryProtocol {
    private var interactions: [Interaction] = []

    func getAll(for friendId: UUID, limit: Int) throws -> [Interaction] {
        Array(interactions
            .filter { $0.friendId == friendId }
            .sorted { $0.occurredAt > $1.occurredAt }
            .prefix(limit))
    }

    func getLatest(for friendId: UUID) throws -> Interaction? {
        interactions
            .filter { $0.friendId == friendId }
            .max(by: { $0.occurredAt < $1.occurredAt })
    }

    func save(_ interaction: inout Interaction) throws {
        if let idx = interactions.firstIndex(where: { $0.id == interaction.id }) {
            interactions[idx] = interaction
        } else {
            interactions.append(interaction)
        }
    }

    func delete(_ id: UUID) throws {
        interactions.removeAll { $0.id == id }
    }
}
