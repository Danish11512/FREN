import Testing
import Foundation
@testable import FRENCore

struct FriendListViewModelTests {

    @Test func loadWithNoFriends() throws {
        let friendRepo = MockFriendRepository()
        let interactionRepo = MockInteractionRepository()
        let vm = FriendListViewModel(friendRepo: friendRepo, interactionRepo: interactionRepo)
        vm.load()
        #expect(vm.friends.isEmpty)
        #expect(vm.overdueFriends.isEmpty)
    }

    @Test func loadWithFriends() throws {
        let friendRepo = MockFriendRepository()
        let interactionRepo = MockInteractionRepository()
        var friend = Friend(name: "Alice")
        try friendRepo.save(&friend)

        let vm = FriendListViewModel(friendRepo: friendRepo, interactionRepo: interactionRepo)
        vm.load()
        #expect(vm.friends.count == 1)
        #expect(vm.friends[0].friend.name == "Alice")
    }

    @Test func deleteFriendRemovesFromList() throws {
        let friendRepo = MockFriendRepository()
        let interactionRepo = MockInteractionRepository()
        var friend = Friend(name: "Bob")
        try friendRepo.save(&friend)

        let vm = FriendListViewModel(friendRepo: friendRepo, interactionRepo: interactionRepo)
        vm.load()
        #expect(vm.friends.count == 1)

        vm.deleteFriend(friend.id)
        #expect(vm.friends.isEmpty)
    }

    @Test func overdueFriendsPopulated() throws {
        let friendRepo = MockFriendRepository()
        let interactionRepo = MockInteractionRepository()
        var active = Friend(name: "Active")
        try friendRepo.save(&active)
        var inactive = Friend(name: "Inactive")
        try friendRepo.save(&inactive)

        // Active friend has a recent interaction
        var interaction = Interaction(friendId: active.id, summary: "Recent", occurredAt: Date())
        try interactionRepo.save(&interaction)

        let vm = FriendListViewModel(friendRepo: friendRepo, interactionRepo: interactionRepo)
        vm.load()
        #expect(!vm.overdueFriends.isEmpty)
        #expect(vm.overdueFriends.count == 1)
        #expect(vm.overdueFriends[0].friend.name == "Inactive")
    }
}
