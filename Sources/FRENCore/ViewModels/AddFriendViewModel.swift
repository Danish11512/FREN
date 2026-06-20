import Foundation
import Observation

@Observable
final class AddFriendViewModel {
    private let friendRepo: FriendRepositoryProtocol

    var name = ""
    var notes = ""
    var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }
    var error: String?

    init(friendRepo: FriendRepositoryProtocol) {
        self.friendRepo = friendRepo
    }

    func save() throws -> Friend {
        var friend = Friend(name: name.trimmingCharacters(in: .whitespaces), notes: notes.isEmpty ? nil : notes)
        try friendRepo.save(&friend)
        return friend
    }
}
