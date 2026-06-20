import Foundation
import Observation

@Observable
final class FriendDetailViewModel {
    let friendRepo: FriendRepositoryProtocol
    let channelRepo: ChannelRepositoryProtocol
    let interactionRepo: InteractionRepositoryProtocol
    let lifeContextRepo: LifeContextRepositoryProtocol

    var friend: Friend?
    var channels: [Channel] = []
    var interactions: [Interaction] = []
    var activeContexts: [LifeContext] = []
    var brief: String = ""
    var lastContactDate: Date?
    var isLoading = false
    var error: String?

    init(friendRepo: FriendRepositoryProtocol, channelRepo: ChannelRepositoryProtocol,
         interactionRepo: InteractionRepositoryProtocol, lifeContextRepo: LifeContextRepositoryProtocol) {
        self.friendRepo = friendRepo
        self.channelRepo = channelRepo
        self.interactionRepo = interactionRepo
        self.lifeContextRepo = lifeContextRepo
    }

    func load(friendId: UUID) {
        isLoading = true
        error = nil
        do {
            friend = try friendRepo.getByID(friendId)
            channels = try channelRepo.getAll(for: friendId)
            interactions = try interactionRepo.getAll(for: friendId, limit: 50)
            activeContexts = try lifeContextRepo.getActive(for: friendId)

            let lastContactUseCase = LastContactUseCase(interactionRepo: interactionRepo)
            lastContactDate = try lastContactUseCase.execute(friendId: friendId)

            let briefUseCase = FriendBriefUseCase(interactionRepo: interactionRepo, lifeContextRepo: lifeContextRepo)
            brief = try briefUseCase.execute(friendId: friendId)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func deleteChannel(_ id: UUID) {
        guard let friendId = friend?.id else { return }
        do {
            try channelRepo.delete(id)
            load(friendId: friendId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func markContextInactive(_ id: UUID) {
        guard let friendId = friend?.id else { return }
        do {
            try lifeContextRepo.markInactive(id)
            load(friendId: friendId)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
