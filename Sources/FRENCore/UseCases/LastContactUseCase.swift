import Foundation

struct LastContactUseCase {
    let interactionRepo: InteractionRepositoryProtocol

    /// Returns the date of the most recent interaction for a friend, or nil if none.
    func execute(friendId: UUID) throws -> Date? {
        try interactionRepo.getLatest(for: friendId)?.occurredAt
    }

    /// Returns the number of days since the last interaction, or nil if none.
    func daysSinceLastContact(friendId: UUID) throws -> Int? {
        guard let date = try execute(friendId: friendId) else { return nil }
        return Calendar.current.dateComponents([.day], from: date, to: Date()).day
    }
}
