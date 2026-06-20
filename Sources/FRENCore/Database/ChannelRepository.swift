import Foundation
import GRDB

// MARK: - Protocol

protocol ChannelRepositoryProtocol: Sendable {
    func getAll(for friendId: UUID) throws -> [Channel]
    func getPrimary(for friendId: UUID) throws -> Channel?
    func save(_ channel: inout Channel) throws
    func delete(_ id: UUID) throws
}

// MARK: - GRDB Implementation

struct ChannelRepository: ChannelRepositoryProtocol {
    let db: AppDatabase

    func getAll(for friendId: UUID) throws -> [Channel] {
        try db.dbPool.read { db in
            try Channel
                .filter(Column("friendId") == friendId.uuidString)
                .order(Column("isPrimary").desc, Column("platform").asc)
                .fetchAll(db)
        }
    }

    func getPrimary(for friendId: UUID) throws -> Channel? {
        try db.dbPool.read { db in
            try Channel
                .filter(Column("friendId") == friendId.uuidString && Column("isPrimary") == true)
                .fetchOne(db)
        }
    }

    func save(_ channel: inout Channel) throws {
        channel.updatedAt = Date()
        try db.dbPool.write { db in
            try channel.save(db)
        }
    }

    func delete(_ id: UUID) throws {
        try db.dbPool.write { db in
            _ = try Channel.deleteOne(db, key: id)
        }
    }
}
