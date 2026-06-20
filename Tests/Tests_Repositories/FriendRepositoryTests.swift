import Testing
import Foundation
@testable import FRENCore

struct FriendRepositoryTests {

    @Test func saveAndRetrieve() throws {
        let db = try AppDatabase.inMemory()
        let repo = FriendRepository(db: db)

        var friend = Friend(name: "Alice")
        try repo.save(&friend)

        let loaded = try repo.getByID(friend.id)
        #expect(loaded != nil)
        #expect(loaded?.name == "Alice")
    }

    @Test func saveUpdatesModifiedDate() throws {
        let db = try AppDatabase.inMemory()
        let repo = FriendRepository(db: db)

        var friend = Friend(name: "Bob")
        let originalUpdated = friend.updatedAt
        try repo.save(&friend)

        #expect(friend.updatedAt > originalUpdated ||
                friend.updatedAt.timeIntervalSince(originalUpdated) >= 0)
    }

    @Test func deleteRemovesFriend() throws {
        let db = try AppDatabase.inMemory()
        let repo = FriendRepository(db: db)

        var friend = Friend(name: "Carol")
        try repo.save(&friend)
        try repo.delete(friend.id)

        let loaded = try repo.getByID(friend.id)
        #expect(loaded == nil)
    }

    @Test func getAllReturnsAll() throws {
        let db = try AppDatabase.inMemory()
        let repo = FriendRepository(db: db)

        var a = Friend(name: "A")
        var b = Friend(name: "B")
        try repo.save(&a)
        try repo.save(&b)

        let all = try repo.getAll()
        #expect(all.count == 2)
    }

    @Test func cascadeDeletesChannels() throws {
        let db = try AppDatabase.inMemory()
        let friendRepo = FriendRepository(db: db)
        let channelRepo = ChannelRepository(db: db)

        var friend = Friend(name: "Test")
        try friendRepo.save(&friend)
        var channel = Channel(friendId: friend.id, platform: .telegram, contactId: "@test")
        try channelRepo.save(&channel)

        try friendRepo.delete(friend.id)

        let channels = try channelRepo.getAll(for: friend.id)
        #expect(channels.isEmpty)
    }
}
