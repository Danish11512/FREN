import Foundation
import GRDB

// MARK: - Protocol

protocol FriendRepositoryProtocol: Sendable {
    func getAll() throws -> [Friend]
    func getAllSortedByLastContact() throws -> [(friend: Friend, lastContact: Date?)]
    func getOverdue(after days: Int) throws -> [(friend: Friend, daysSinceContact: Int)]
    func getByID(_ id: UUID) throws -> Friend?
    func save(_ friend: inout Friend) throws
    func delete(_ id: UUID) throws
}

// MARK: - GRDB Implementation

struct FriendRepository: FriendRepositoryProtocol {
    let db: AppDatabase

    func getAll() throws -> [Friend] {
        try db.dbPool.read { db in
            try Friend.order(Column("sortOrder")).fetchAll(db)
        }
    }

    func getAllSortedByLastContact() throws -> [(friend: Friend, lastContact: Date?)] {
        try db.dbPool.read { db in
            let sql = """
                SELECT f.*, MAX(i.occurredAt) AS lastContact
                FROM friend f
                LEFT JOIN interaction i ON i.friendId = f.id
                GROUP BY f.id
                ORDER BY lastContact ASC NULLS FIRST
                """
            let rows = try Row.fetchAll(db, sql: sql)
            return try rows.map { row in
                let friend = try Friend(row: row)
                let lastContact = row["lastContact"] as? Date
                return (friend: friend, lastContact: lastContact)
            }
        }
    }

    func getOverdue(after days: Int) throws -> [(friend: Friend, daysSinceContact: Int)] {
        try db.dbPool.read { db in
            let sql = """
                SELECT f.*, MAX(i.occurredAt) AS lastContact,
                       CAST(julianday('now') - julianday(MAX(i.occurredAt)) AS INTEGER) AS daysSince
                FROM friend f
                LEFT JOIN interaction i ON i.friendId = f.id
                GROUP BY f.id
                HAVING daysSince > ? OR daysSince IS NULL
                ORDER BY daysSince DESC
                """
            let rows = try Row.fetchAll(db, sql: sql, arguments: [days])
            return try rows.map { row in
                let friend = try Friend(row: row)
                let days = row["daysSince"] as? Int ?? 9999
                return (friend: friend, daysSinceContact: days)
            }
        }
    }

    func getByID(_ id: UUID) throws -> Friend? {
        try db.dbPool.read { db in
            try Friend.filter(id: id).fetchOne(db)
        }
    }

    func save(_ friend: inout Friend) throws {
        friend.updatedAt = Date()
        try db.dbPool.write { db in
            try friend.save(db)
        }
    }

    func delete(_ id: UUID) throws {
        try db.dbPool.write { db in
            _ = try Friend.deleteOne(db, key: id)
        }
    }
}
