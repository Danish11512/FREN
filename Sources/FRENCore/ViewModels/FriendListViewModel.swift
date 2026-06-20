import Foundation
import Observation

@Observable
final class FriendListViewModel {
    let friendRepo: FriendRepositoryProtocol
    let interactionRepo: InteractionRepositoryProtocol

    var friends: [(friend: Friend, lastContact: Date?)] = []
    var overdueFriends: [(friend: Friend, daysSinceContact: Int)] = []
    var isLoading = false
    var error: String?

    init(friendRepo: FriendRepositoryProtocol, interactionRepo: InteractionRepositoryProtocol) {
        self.friendRepo = friendRepo
        self.interactionRepo = interactionRepo
    }

    func load() {
        isLoading = true
        error = nil
        do {
            friends = try friendRepo.getAllSortedByLastContact()
            let overdueUseCase = OverdueFriendsUseCase(friendRepo: friendRepo)
            overdueFriends = try overdueUseCase.execute()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func deleteFriend(_ id: UUID) {
        do {
            try friendRepo.delete(id)
            load()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
