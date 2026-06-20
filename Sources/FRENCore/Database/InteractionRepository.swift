import Foundation
import GRDB

// MARK: - Protocol

public protocol InteractionRepositoryProtocol: Sendable {
    func getAll(for friendId: UUID, limit: Int) throws -> [Interaction]
    func getLatest(for friendId: UUID) throws -> Interaction?
    func save(_ interaction: inout Interaction) throws
    func delete(_ id: UUID) throws
}

// MARK: - GRDB Implementation

public struct InteractionRepository: InteractionRepositoryProtocol {
    public let db: AppDatabase

    public init(db: AppDatabase) { self.db = db }

    public func getAll(for friendId: UUID, limit: Int = 50) throws -> [Interaction] {
        try db.dbPool.read { db in
            try Interaction
                .filter(Column("friendId") == friendId.uuidString)
                .order(Column("occurredAt").desc)
                .limit(limit)
                .fetchAll(db)
        }
    }

    public func getLatest(for friendId: UUID) throws -> Interaction? {
        try db.dbPool.read { db in
            try Interaction
                .filter(Column("friendId") == friendId.uuidString)
                .order(Column("occurredAt").desc)
                .fetchOne(db)
        }
    }

    public func save(_ interaction: inout Interaction) throws {
        interaction.updatedAt = Date()
        try db.dbPool.write { db in
            try interaction.save(db)
        }
    }

    public func delete(_ id: UUID) throws {
        try db.dbPool.write { db in
            _ = try Interaction.deleteOne(db, key: id)
        }
    }
}
