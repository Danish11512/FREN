import Foundation
@testable import FRENCore

final class MockFriendRepository: @unchecked Sendable, FriendRepositoryProtocol {
    private var friends: [Friend] = []
    private var interactions: [Interaction] = []

    func getAll() throws -> [Friend] {
        friends
    }

    func getAllSortedByLastContact() throws -> [(friend: Friend, lastContact: Date?)] {
        // Sort by last interaction date (nil = oldest)
        friends.map { friend in
            let last = interactions
                .filter { $0.friendId == friend.id }
                .max(by: { $0.occurredAt < $1.occurredAt })?
                .occurredAt
            return (friend: friend, lastContact: last)
        }.sorted { a, b in
            switch (a.lastContact, b.lastContact) {
            case (nil, nil): return true
            case (nil, _): return true
            case (_, nil): return false
            case let (a?, b?): return a < b
            }
        }
    }

    func getOverdue(after days: Int) throws -> [(friend: Friend, daysSinceContact: Int)] {
        let now = Date()
        return friends.compactMap { friend in
            let last = interactions
                .filter { $0.friendId == friend.id }
                .max(by: { $0.occurredAt < $1.occurredAt })?
                .occurredAt
            guard let last else { return (friend: friend, daysSinceContact: 9999)}
            let daysSince = Calendar.current.dateComponents([.day], from: last, to: now).day ?? 0
            guard daysSince > days else { return nil }
            return (friend: friend, daysSinceContact: daysSince)
        }.sorted { $0.daysSinceContact > $1.daysSinceContact }
    }

    func getByID(_ id: UUID) throws -> Friend? {
        friends.first { $0.id == id }
    }

    func save(_ friend: inout Friend) throws {
        if let idx = friends.firstIndex(where: { $0.id == friend.id }) {
            friends[idx] = friend
        } else {
            friends.append(friend)
        }
    }

    func delete(_ id: UUID) throws {
        friends.removeAll { $0.id == id }
        interactions.removeAll { $0.friendId == id }
    }
}
