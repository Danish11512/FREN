import Foundation
import GRDB

// MARK: - Protocol

protocol LifeContextRepositoryProtocol: Sendable {
    func getActive(for friendId: UUID) throws -> [LifeContext]
    func getAll(for friendId: UUID) throws -> [LifeContext]
    func save(_ context: inout LifeContext) throws
    func delete(_ id: UUID) throws
    func markInactive(_ id: UUID) throws
}

// MARK: - GRDB Implementation

struct LifeContextRepository: LifeContextRepositoryProtocol {
    let db: AppDatabase

    func getActive(for friendId: UUID) throws -> [LifeContext] {
        try db.dbPool.read { db in
            try LifeContext
                .filter(Column("friendId") == friendId.uuidString && Column("isActive") == true)
                .order(Column("createdAt").desc)
                .fetchAll(db)
        }
    }

    func getAll(for friendId: UUID) throws -> [LifeContext] {
        try db.dbPool.read { db in
            try LifeContext
                .filter(Column("friendId") == friendId.uuidString)
                .order(Column("createdAt").desc)
                .fetchAll(db)
        }
    }

    func save(_ context: inout LifeContext) throws {
        context.updatedAt = Date()
        try db.dbPool.write { db in
            try context.save(db)
        }
    }

    func delete(_ id: UUID) throws {
        try db.dbPool.write { db in
            _ = try LifeContext.deleteOne(db, key: id)
        }
    }

    func markInactive(_ id: UUID) throws {
        try db.dbPool.write { db in
            try db.execute(sql: "UPDATE lifeContext SET isActive = 0, updatedAt = ? WHERE id = ?",
                          arguments: [Date(), id.uuidString])
        }
    }
}
