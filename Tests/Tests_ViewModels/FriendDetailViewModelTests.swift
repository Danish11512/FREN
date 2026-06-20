import Testing
import Foundation
@testable import FRENCore

struct FriendDetailViewModelTests {

    @Test func loadPopulatesAllSections() throws {
        let friendRepo = MockFriendRepository()
        let channelRepo = MockChannelRepository()
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()

        var friend = Friend(name: "Alice")
        try friendRepo.save(&friend)

        var channel = Channel(friendId: friend.id, platform: .telegram, contactId: "@alice")
        try channelRepo.save(&channel)

        var interaction = Interaction(friendId: friend.id, summary: "Had coffee")
        try interactionRepo.save(&interaction)

        var context = LifeContext(friendId: friend.id, content: "New job")
        try contextRepo.save(&context)

        let vm = FriendDetailViewModel(
            friendRepo: friendRepo, channelRepo: channelRepo,
            interactionRepo: interactionRepo, lifeContextRepo: contextRepo
        )
        vm.load(friendId: friend.id)

        #expect(vm.friend?.name == "Alice")
        #expect(vm.channels.count == 1)
        #expect(vm.channels[0].platform == .telegram)
        #expect(vm.interactions.count == 1)
        #expect(vm.interactions[0].summary == "Had coffee")
        #expect(vm.activeContexts.count == 1)
        #expect(vm.activeContexts[0].content == "New job")
    }

    @Test func loadNonExistentFriend() throws {
        let friendRepo = MockFriendRepository()
        let channelRepo = MockChannelRepository()
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()

        let vm = FriendDetailViewModel(
            friendRepo: friendRepo, channelRepo: channelRepo,
            interactionRepo: interactionRepo, lifeContextRepo: contextRepo
        )
        vm.load(friendId: UUID())

        #expect(vm.friend == nil)
        #expect(vm.channels.isEmpty)
        #expect(vm.interactions.isEmpty)
        #expect(vm.activeContexts.isEmpty)
    }

    @Test func lastContactDateComputed() throws {
        let friendRepo = MockFriendRepository()
        let channelRepo = MockChannelRepository()
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()

        var friend = Friend(name: "Bob")
        try friendRepo.save(&friend)

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        var interaction = Interaction(friendId: friend.id, summary: "Yesterday chat",
                                       occurredAt: yesterday)
        try interactionRepo.save(&interaction)

        let vm = FriendDetailViewModel(
            friendRepo: friendRepo, channelRepo: channelRepo,
            interactionRepo: interactionRepo, lifeContextRepo: contextRepo
        )
        vm.load(friendId: friend.id)

        #expect(vm.lastContactDate != nil)
    }

    @Test func markContextInactive() throws {
        let friendRepo = MockFriendRepository()
        let channelRepo = MockChannelRepository()
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()

        var friend = Friend(name: "Carol")
        try friendRepo.save(&friend)
        var context = LifeContext(friendId: friend.id, content: "Old thing")
        try contextRepo.save(&context)

        let vm = FriendDetailViewModel(
            friendRepo: friendRepo, channelRepo: channelRepo,
            interactionRepo: interactionRepo, lifeContextRepo: contextRepo
        )
        vm.load(friendId: friend.id)
        #expect(vm.activeContexts.count == 1)

        vm.markContextInactive(context.id)
        #expect(vm.activeContexts.isEmpty)
    }
}
