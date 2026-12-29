import Foundation
import GRDB
import Testing
@testable import running_app

@MainActor
struct RunDatabaseMigrationTests {
    @Test(arguments: ["createRun", "addUuidToRun", "v2_addComfortAndNote", "v3_addChips"])
    func oldHistorySurvivesUpgrade(from stage: String) throws {
        try withDatabaseFile { path in
            let queue = try DatabaseQueue(path: path)
            try legacyMigrator.migrate(queue, upTo: stage)
            try queue.write { db in
                try db.execute(sql: """
                    INSERT INTO run (id, startDate, duration, calories) VALUES
                    (7, '2025-01-02 03:04:05.000', 123.5, 42),
                    (19, '2025-06-07 08:09:10.000', 987.25, 123)
                    """)
                if stage == "v2_addComfortAndNote" || stage == "v3_addChips" {
                    try db.execute(sql: """
                        UPDATE run SET comfort = 4, note = 'Good run / Хорошая пробежка' WHERE id = 19
                        """)
                }
                if stage == "v3_addChips" {
                    try db.execute(sql: "UPDATE run SET chips = '[\"park\",\"rain\"]' WHERE id = 19")
                }
            }
            let before = try payloads(in: queue)
            let database = try AppDatabase(dbQueue: queue)
            let ids = try verifyHistory(database, expected: before)
            try queue.close()

            let reopened = try DatabaseQueue(path: path)
            let reopenedDatabase = try AppDatabase(dbQueue: reopened)
            #expect(try verifyHistory(reopenedDatabase, expected: before) == ids)
            try reopened.close()
        }
    }

    @Test(arguments: ["addUuidToRun", "v3_addChips"])
    func repairsInvalidAndDuplicateUUIDsAndPreservesValidIDs(from stage: String) throws {
        try withDatabaseFile { path in
            let queue = try DatabaseQueue(path: path)
            try legacyMigrator.migrate(queue, upTo: stage)
            let uniqueBlob = UUID()
            let uniqueText = UUID()
            let duplicate = UUID()
            let identifiers: [DatabaseValue] = [
                "".databaseValue, "invalid".databaseValue, uniqueBlob.databaseValue,
                uniqueText.uuidString.lowercased().databaseValue,
                duplicate.uuidString.databaseValue, duplicate.databaseValue,
                duplicate.uuidString.lowercased().databaseValue, Data([1, 2, 3]).databaseValue
            ]
            try queue.write { db in
                for (offset, identifier) in identifiers.enumerated() {
                    try db.execute(sql: """
                        INSERT INTO run (id, uuid, startDate, duration, calories)
                        VALUES (?, ?, '2025-01-02 03:04:05.000', ?, ?)
                        """, arguments: [offset + 1, identifier, Double(offset) + 60.5, offset + 10])
                }
                if stage == "v3_addChips" {
                    try db.execute(sql: """
                        UPDATE run SET comfort = 3, note = 'Заметка / Note', chips = '["park"]'
                        """)
                }
            }
            let before = try payloads(in: queue)
            let database = try AppDatabase(dbQueue: queue)
            let ids = try verifyHistory(database, expected: before)
            #expect(ids[3] == uniqueBlob)
            #expect(ids[4] == uniqueText)
            #expect(ids[5] == duplicate)
            #expect(ids[6] != duplicate)
            #expect(ids[7] != duplicate)

            let repository = GRDBRunRepository(database: database)
            let run = RunModel(startDate: Date(timeIntervalSince1970: 123), duration: 80, calories: 8)
            try repository.save(run)
            let storageType = try queue.read { db in
                try String.fetchOne(db, sql: "SELECT typeof(uuid) FROM run WHERE uuid = ?", arguments: [run.id])
            }
            #expect(storageType == "blob")
            #expect(try repository.fetch(id: run.id)?.id == run.id)
            #expect(throws: DatabaseError.self) { try repository.save(run) }
            #expect(throws: DatabaseError.self) {
                try queue.write { db in
                    try db.execute(sql: "UPDATE run SET uuid = ? WHERE id = 1", arguments: [uniqueBlob])
                }
            }
            try repository.delete(id: run.id)
            try queue.close()

            let reopened = try DatabaseQueue(path: path)
            #expect(try verifyHistory(AppDatabase(dbQueue: reopened), expected: before) == ids)
            try reopened.close()
        }
    }

    // Independent historical schema: fixtures must not inherit the repair under test.
    private var legacyMigrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        migrator.registerMigration("createRun") { db in
            try db.execute(sql: """
                CREATE TABLE run (id INTEGER PRIMARY KEY AUTOINCREMENT,
                startDate DATETIME NOT NULL, duration DOUBLE NOT NULL,
                calories INTEGER NOT NULL DEFAULT 0)
                """)
        }
        migrator.registerMigration("addUuidToRun") { db in
            try db.execute(sql: "ALTER TABLE run ADD COLUMN uuid TEXT NOT NULL DEFAULT ''")
        }
        migrator.registerMigration("v2_addComfortAndNote") { db in
            try db.execute(sql: "ALTER TABLE run ADD COLUMN comfort INTEGER")
            try db.execute(sql: "ALTER TABLE run ADD COLUMN note TEXT")
        }
        migrator.registerMigration("v3_addChips") { db in
            try db.execute(sql: "ALTER TABLE run ADD COLUMN chips TEXT")
        }
        return migrator
    }

    private func payloads(in queue: DatabaseQueue) throws -> [Row] {
        try queue.read { db in
            let columns = try db.columns(in: "run").map(\.name).filter { $0 != "uuid" }
            return try Row.fetchAll(db, sql: "SELECT \(columns.joined(separator: ", ")) FROM run ORDER BY id")
        }
    }

    @discardableResult
    private func verifyHistory(_ database: AppDatabase, expected: [Row]) throws -> [Int64: UUID] {
        let queue = database.dbQueue
        let after = try payloads(in: queue)
        #expect(after.count == expected.count)
        for (old, new) in zip(expected, after) {
            for column in old.columnNames {
                #expect(old[column] as DatabaseValue == new[column] as DatabaseValue)
            }
        }
        let repository = GRDBRunRepository(database: database)
        let runs = try repository.fetchAll()
        let records = try queue.read { db in try RunRecord.order(Column("id")).fetchAll(db) }
        #expect(runs.count == expected.count)
        #expect(Set(runs.map(\.id)).count == expected.count)
        var ids: [Int64: UUID] = [:]
        for record in records {
            let primaryKey = try #require(record.id)
            ids[primaryKey] = record.uuid
            let run = try #require(try repository.fetch(id: record.uuid))
            #expect(run.startDate == record.startDate)
            #expect(run.duration == record.duration)
            #expect(run.calories == record.calories)
            #expect(run.comfort == record.comfort)
            #expect(run.note == record.note)
            #expect(run.chips == record.chips ?? [])
        }
        return ids
    }

    private func withDatabaseFile(_ body: (String) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try body(folder.appendingPathComponent("history.sqlite").path)
    }
}
