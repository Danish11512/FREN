import Foundation

struct FriendBriefUseCase {
    let interactionRepo: InteractionRepositoryProtocol
    let lifeContextRepo: LifeContextRepositoryProtocol

    /// Generates a brief summary of a friend's current context.
    /// Combines recent interactions and active life context into a short paragraph.
    func execute(friendId: UUID) throws -> String {
        let recentInteractions = try interactionRepo.getAll(for: friendId, limit: 3)
        let activeContext = try lifeContextRepo.getActive(for: friendId)

        var parts: [String] = []

        let recentSummary = recentInteractions
            .prefix(3)
            .map { $0.summary }
            .joined(separator: "; ")
        if !recentSummary.isEmpty {
            parts.append("Recent: \(recentSummary)")
        }

        for context in activeContext {
            parts.append(context.content)
        }

        return parts.isEmpty ? "No recent info" : parts.joined(separator: " · ")
    }
}
