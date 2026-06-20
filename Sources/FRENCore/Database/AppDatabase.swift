import Foundation
import GRDB

/// Thread-safe database manager. Provides a single writer DatabasePool.
public final class AppDatabase: Sendable {
    public let dbPool: DatabasePool

    public init(_ dbPool: DatabasePool) {
        self.dbPool = dbPool
        try? migrator.migrate(dbPool)
    }

    /// Creates an in-memory database for testing.
    public static func inMemory() throws -> AppDatabase {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("fren-test-\(UUID().uuidString).sqlite").path
        let dbPool = try DatabasePool(path: path)
        return AppDatabase(dbPool)
    }

    /// Creates a file-based database at the given path.
    public static func atPath(_ path: String) throws -> AppDatabase {
        let dbPool = try DatabasePool(path: path)
        return AppDatabase(dbPool)
    }

    // MARK: - Migrations

    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        migrator.registerMigration("v1") { db in
            try db.create(table: "friend") { t in
                t.column("id", .text).primaryKey()
                t.column("name", .text).notNull()
                t.column("photoPath", .text)
                t.column("notes", .text)
                t.column("sortOrder", .integer).notNull().defaults(to: 0)
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }
            try db.create(table: "channel") { t in
                t.column("id", .text).primaryKey()
                t.column("friendId", .text).notNull().references("friend", onDelete: .cascade)
                t.column("platform", .text).notNull()
                t.column("contactId", .text).notNull()
                t.column("displayName", .text)
                t.column("isPrimary", .boolean).notNull().defaults(to: false)
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }
            try db.create(table: "interaction") { t in
                t.column("id", .text).primaryKey()
                t.column("friendId", .text).notNull().references("friend", onDelete: .cascade)
                t.column("channelId", .text).references("channel", onDelete: .setNull)
                t.column("summary", .text).notNull()
                t.column("kind", .text).notNull().defaults(to: "chat")
                t.column("occurredAt", .datetime).notNull()
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }
            try db.create(table: "lifeContext") { t in
                t.column("id", .text).primaryKey()
                t.column("friendId", .text).notNull().references("friend", onDelete: .cascade)
                t.column("content", .text).notNull()
                t.column("category", .text).notNull().defaults(to: "other")
                t.column("isActive", .boolean).notNull().defaults(to: true)
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }
            try db.create(index: "idx_channel_friendId", on: "channel", columns: ["friendId"])
            try db.create(index: "idx_interaction_friendId_occurredAt", on: "interaction", columns: ["friendId", "occurredAt"])
            try db.create(index: "idx_lifeContext_friendId_active", on: "lifeContext", columns: ["friendId", "isActive"])
        }
        return migrator
    }
}
