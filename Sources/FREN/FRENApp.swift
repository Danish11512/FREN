import SwiftUI
import FRENCore

@main
struct FRENApp: App {
    let db: AppDatabase
    let friendRepo: FriendRepository
    let channelRepo: ChannelRepository
    let interactionRepo: InteractionRepository
    let lifeContextRepo: LifeContextRepository

    init() {
        let db = try! AppDatabase.atPath(
            FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                .appendingPathComponent("fren.sqlite").path
        )
        self.db = db
        self.friendRepo = FriendRepository(db: db)
        self.channelRepo = ChannelRepository(db: db)
        self.interactionRepo = InteractionRepository(db: db)
        self.lifeContextRepo = LifeContextRepository(db: db)
    }

    var body: some Scene {
        WindowGroup {
            FriendListView(
                friendRepo: friendRepo, channelRepo: channelRepo,
                interactionRepo: interactionRepo, lifeContextRepo: lifeContextRepo
            )
        }
    }
}
