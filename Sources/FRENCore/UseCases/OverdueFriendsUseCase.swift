import Foundation

struct OverdueFriendsUseCase {
    let friendRepo: FriendRepositoryProtocol

    /// Returns friends with no interaction in the last N days, sorted by most overdue first.
    func execute(days: Int = 30) throws -> [(friend: Friend, daysSinceContact: Int)] {
        try friendRepo.getOverdue(after: days)
    }
}
