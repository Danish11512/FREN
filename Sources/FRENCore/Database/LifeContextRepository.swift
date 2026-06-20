import Foundation
import GRDB

// MARK: - Protocol

public protocol LifeContextRepositoryProtocol: Sendable {
    func getActive(for friendId: UUID) throws -> [LifeContext]
    func getAll(for friendId: UUID) throws -> [LifeContext]
    func save(_ context: inout LifeContext) throws
    func delete(_ id: UUID) throws
    func markInactive(_ id: UUID) throws
}

// MARK: - GRDB Implementation

public struct LifeContextRepository: LifeContextRepositoryProtocol {
    public let db: AppDatabase

    public init(db: AppDatabase) { self.db = db }

    public func getActive(for friendId: UUID) throws -> [LifeContext] {
        try db.dbPool.read { db in
            try LifeContext
                .filter(Column("friendId") == friendId.uuidString && Column("isActive") == true)
                .order(Column("createdAt").desc)
                .fetchAll(db)
        }
    }

    public func getAll(for friendId: UUID) throws -> [LifeContext] {
        try db.dbPool.read { db in
            try LifeContext
                .filter(Column("friendId") == friendId.uuidString)
                .order(Column("createdAt").desc)
                .fetchAll(db)
        }
    }

    public func save(_ context: inout LifeContext) throws {
        context.updatedAt = Date()
        try db.dbPool.write { db in
            try context.save(db)
        }
    }

    public func delete(_ id: UUID) throws {
        try db.dbPool.write { db in
            _ = try LifeContext.deleteOne(db, key: id)
        }
    }

    public func markInactive(_ id: UUID) throws {
        try db.dbPool.write { db in
            try db.execute(sql: "UPDATE lifeContext SET isActive = 0, updatedAt = ? WHERE id = ?",
                          arguments: [Date(), id.uuidString])
        }
    }
}
