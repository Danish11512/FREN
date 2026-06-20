import Foundation
@testable import FRENCore

final class MockLifeContextRepository: @unchecked Sendable, LifeContextRepositoryProtocol {
    private var contexts: [LifeContext] = []

    func getActive(for friendId: UUID) throws -> [LifeContext] {
        contexts.filter { $0.friendId == friendId && $0.isActive }
    }

    func getAll(for friendId: UUID) throws -> [LifeContext] {
        contexts.filter { $0.friendId == friendId }
    }

    func save(_ context: inout LifeContext) throws {
        if let idx = contexts.firstIndex(where: { $0.id == context.id }) {
            contexts[idx] = context
        } else {
            contexts.append(context)
        }
    }

    func delete(_ id: UUID) throws {
        contexts.removeAll { $0.id == id }
    }

    func markInactive(_ id: UUID) throws {
        if let idx = contexts.firstIndex(where: { $0.id == id }) {
            contexts[idx].isActive = false
        }
    }
}
