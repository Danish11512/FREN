import Testing
import Foundation
@testable import FRENCore

struct LastContactUseCaseTests {

    @Test func noInteractionsReturnsNil() throws {
        let repo = MockInteractionRepository()
        let useCase = LastContactUseCase(interactionRepo: repo)
        let date = try useCase.execute(friendId: UUID())
        #expect(date == nil)
    }

    @Test func mostRecentInteractionDateReturned() throws {
        let repo = MockInteractionRepository()
        let friendId = UUID()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: today)!

        var old = Interaction(friendId: friendId, summary: "Old", occurredAt: lastWeek)
        try repo.save(&old)
        var recent = Interaction(friendId: friendId, summary: "Recent", occurredAt: yesterday)
        try repo.save(&recent)

        let useCase = LastContactUseCase(interactionRepo: repo)
        let date = try useCase.execute(friendId: friendId)
        #expect(date?.timeIntervalSince1970 == yesterday.timeIntervalSince1970)
    }

    @Test func daysSinceLastContact() throws {
        let repo = MockInteractionRepository()
        let friendId = UUID()
        let tenDaysAgo = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        var interaction = Interaction(friendId: friendId, summary: "Test", occurredAt: tenDaysAgo)
        try repo.save(&interaction)

        let useCase = LastContactUseCase(interactionRepo: repo)
        let days = try useCase.daysSinceLastContact(friendId: friendId)
        #expect(days == 10)
    }

    @Test func daysSinceNilWhenNoInteractions() throws {
        let repo = MockInteractionRepository()
        let useCase = LastContactUseCase(interactionRepo: repo)
        let days = try useCase.daysSinceLastContact(friendId: UUID())
        #expect(days == nil)
    }
}
