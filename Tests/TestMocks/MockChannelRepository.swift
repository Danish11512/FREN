import Foundation
@testable import FRENCore

final class MockChannelRepository: @unchecked Sendable, ChannelRepositoryProtocol {
    private var channels: [Channel] = []

    func getAll(for friendId: UUID) throws -> [Channel] {
        channels.filter { $0.friendId == friendId }
    }

    func getPrimary(for friendId: UUID) throws -> Channel? {
        channels.first { $0.friendId == friendId && $0.isPrimary }
    }

    func save(_ channel: inout Channel) throws {
        if let idx = channels.firstIndex(where: { $0.id == channel.id }) {
            channels[idx] = channel
        } else {
            channels.append(channel)
        }
    }

    func delete(_ id: UUID) throws {
        channels.removeAll { $0.id == id }
    }
}
