import Foundation
import GRDB

struct AppDatabase {
    let dbQueue: DatabaseQueue
    
    init(dbQueue: DatabaseQueue) throws {
        self.dbQueue = dbQueue
        try migrator.migrate(dbQueue)
    }
    
    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        
        migrator.registerMigration("createRun") { db in
            try db.create(table: "run") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("startDate", .datetime).notNull()
                t.column("duration", .double).notNull()
                t.column("calories", .integer).notNull().defaults(to: 0)
            }
        }
        
        migrator.registerMigration("addUuidToRun") { db in
            try db.alter(table: "run") { t in
                t.add(column: "uuid", .text).notNull().defaults(to: "")
            }
        }
        
        migrator.registerMigration("v2_addComfortAndNote") { db in
            try db.alter(table: "run") { t in
                t.add(column: "comfort", .integer)
                t.add(column: "note", .text)
            }
        }
        
        migrator.registerMigration("v3_addChips") { db in
            try db.alter(table: "run") { t in
                t.add(column: "chips", .text)
            }
        }
        migrator.registerMigration("v4_repairRunUUIDs") { db in
            let rows = try Row.fetchAll(db, sql: "SELECT id, uuid FROM run ORDER BY id")
            // Reserve every valid ID before generating replacements, including IDs
            // stored as text. GRDB writes and queries UUIDs as 16-byte blobs.
            var reserved = Set(rows.compactMap { UUID.fromDatabaseValue($0["uuid"]) })
            var assigned = Set<UUID>()

            for row in rows {
                let id: Int64 = row["id"]
                let original = UUID.fromDatabaseValue(row["uuid"])
                let uuid: UUID
                if let original, assigned.insert(original).inserted {
                    // For duplicates, keep the ID on the oldest primary key.
                    uuid = original
                } else {
                    var replacement = UUID()
                    while !reserved.insert(replacement).inserted {
                        replacement = UUID()
                    }
                    assigned.insert(replacement)
                    uuid = replacement
                }
                try db.execute(sql: "UPDATE run SET uuid = ? WHERE id = ?", arguments: [uuid, id])
            }

            try db.create(index: "run_uuid_unique", on: "run", columns: ["uuid"], unique: true)
        }

        return migrator
    }
}

extension AppDatabase {
    private static func makeShared() -> AppDatabase {
        let fileManager = FileManager.default
        let folderUrl = try! fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let dbURL = folderUrl.appendingPathComponent("db.sqlite")
        
        let dbQueue = try! DatabaseQueue(path: dbURL.path)
        
        return try! AppDatabase(dbQueue: dbQueue)
        
    }
    
    static let shared = AppDatabase.makeShared()
}


