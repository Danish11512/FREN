import Testing
import Foundation
@testable import FRENCore

struct FriendBriefUseCaseTests {

    @Test func emptyBriefWhenNoData() throws {
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()
        let useCase = FriendBriefUseCase(interactionRepo: interactionRepo, lifeContextRepo: contextRepo)
        let brief = try useCase.execute(friendId: UUID())
        #expect(brief == "No recent info")
    }

    @Test func includesRecentInteractions() throws {
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()
        let friendId = UUID()

        var interaction = Interaction(friendId: friendId, summary: "Discussed new project",
                                       occurredAt: Date())
        try interactionRepo.save(&interaction)

        let useCase = FriendBriefUseCase(interactionRepo: interactionRepo, lifeContextRepo: contextRepo)
        let brief = try useCase.execute(friendId: friendId)
        #expect(brief.contains("Discussed new project"))
    }

    @Test func includesActiveLifeContext() throws {
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()
        let friendId = UUID()

        var context = LifeContext(friendId: friendId, content: "Started new job at Apple",
                                   category: .work)
        try contextRepo.save(&context)

        let useCase = FriendBriefUseCase(interactionRepo: interactionRepo, lifeContextRepo: contextRepo)
        let brief = try useCase.execute(friendId: friendId)
        #expect(brief.contains("Started new job at Apple"))
    }

    @Test func combinesBothSources() throws {
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()
        let friendId = UUID()

        var interaction = Interaction(friendId: friendId, summary: "Talked about travel plans")
        try interactionRepo.save(&interaction)
        var context = LifeContext(friendId: friendId, content: "Moved to Berlin")
        try contextRepo.save(&context)

        let useCase = FriendBriefUseCase(interactionRepo: interactionRepo, lifeContextRepo: contextRepo)
        let brief = try useCase.execute(friendId: friendId)
        #expect(brief.contains("Talked about travel plans"))
        #expect(brief.contains("Moved to Berlin"))
    }

    @Test func excludesInactiveContext() throws {
        let interactionRepo = MockInteractionRepository()
        let contextRepo = MockLifeContextRepository()
        let friendId = UUID()

        var inactive = LifeContext(friendId: friendId, content: "Old job", isActive: false)
        try contextRepo.save(&inactive)

        let useCase = FriendBriefUseCase(interactionRepo: interactionRepo, lifeContextRepo: contextRepo)
        let brief = try useCase.execute(friendId: friendId)
        #expect(!brief.contains("Old job"))
    }
}
