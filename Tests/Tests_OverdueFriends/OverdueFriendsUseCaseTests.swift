import Testing
import Foundation
@testable import FRENCore

struct OverdueFriendsUseCaseTests {

    @Test func noFriendsNoOverdue() throws {
        let friendRepo = MockFriendRepository()
        let useCase = OverdueFriendsUseCase(friendRepo: friendRepo)
        let overdue = try useCase.execute()
        #expect(overdue.isEmpty)
    }

    @Test func friendWithRecentInteractionNotOverdue() throws {
        let friendRepo = MockFriendRepository()
        var friend = Friend(name: "Alice")
        try friendRepo.save(&friend)
        var interaction = Interaction(friendId: friend.id, summary: "Had lunch", occurredAt: Date())
        let interactionRepo = MockInteractionRepository()
        try interactionRepo.save(&interaction)

        let useCase = OverdueFriendsUseCase(friendRepo: friendRepo)
        let overdue = try useCase.execute(days: 30)
        #expect(overdue.isEmpty)
    }

    @Test func friendWithNoInteractionIsOverdue() throws {
        let friendRepo = MockFriendRepository()
        var friend = Friend(name: "Bob")
        try friendRepo.save(&friend)
        let interactionRepo = MockInteractionRepository()

        let useCase = OverdueFriendsUseCase(friendRepo: friendRepo)
        let overdue = try useCase.execute(days: 30)
        #expect(overdue.count == 1)
        #expect(overdue[0].friend.name == "Bob")
    }

    @Test func friendWithOldInteractionIsOverdue() throws {
        let friendRepo = MockFriendRepository()
        var friend = Friend(name: "Carol")
        try friendRepo.save(&friend)
        let longAgo = Calendar.current.date(byAdding: .day, value: -60, to: Date())!
        var interaction = Interaction(friendId: friend.id, summary: "Old chat", occurredAt: longAgo)
        let interactionRepo = MockInteractionRepository()
        try interactionRepo.save(&interaction)

        let useCase = OverdueFriendsUseCase(friendRepo: friendRepo)
        let overdue = try useCase.execute(days: 30)
        #expect(overdue.count == 1)
    }

    @Test func mixedFriendsOverdueSorter() throws {
        let friendRepo = MockFriendRepository()
        var alice = Friend(name: "Alice")
        try friendRepo.save(&alice)
        var bob = Friend(name: "Bob")
        try friendRepo.save(&bob)
        var carol = Friend(name: "Carol")
        try friendRepo.save(&carol)

        // Bob contacted 45 days ago, Alice 60, Carol never
        let interactionRepo = MockInteractionRepository()
        let aliceDate = Calendar.current.date(byAdding: .day, value: -60, to: Date())!
        var iAlice = Interaction(friendId: alice.id, summary: "Old", occurredAt: aliceDate)
        try interactionRepo.save(&iAlice)
        let bobDate = Calendar.current.date(byAdding: .day, value: -45, to: Date())!
        var iBob = Interaction(friendId: bob.id, summary: "", occurredAt: bobDate)
        try interactionRepo.save(&iBob)

        let useCase = OverdueFriendsUseCase(friendRepo: friendRepo)
        let overdue = try useCase.execute(days: 30)
        #expect(overdue.count == 3)
        // Carol (never) should be first, then Alice (60d), then Bob (45d)
        #expect(overdue[0].friend.name == "Carol")  // nil daysSince = 9999
        #expect(overdue[1].friend.name == "Alice")
        #expect(overdue[2].friend.name == "Bob")
    }
}
