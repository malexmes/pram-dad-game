#if ACCOUNT
    import CloudKit

    /// One record for each player in Apple's CloudKit. Only that player, and the owner of the game, can read it (docs/ACCOUNT.md).
    struct CloudDesk: Desk {
        private var base: CKDatabase { CKContainer(identifier: "iCloud.com.malexmes.pramdad").publicCloudDatabase }
        private func id(_ key: String) -> CKRecord.ID { CKRecord.ID(recordName: "p-" + key) }

        func find(_ key: String) async throws -> [String: Member.Tally]? {
            do {
                let text = try await base.record(for: id(key))["plays"] as? String ?? "{}"
                return (try? JSONDecoder().decode([String: Member.Tally].self, from: Data(text.utf8))) ?? [:]
            } catch let e as CKError where e.code == .unknownItem { return nil }
        }
        func send(_ m: Member) async throws {
            let r = CKRecord(recordType: "Player", recordID: id(m.key))
            r["age"] = m.age
            r["gender"] = m.gender
            r["plays"] = String(data: try JSONEncoder().encode(m.plays), encoding: .utf8)
            let (done, _) = try await base.modifyRecords(saving: [r], deleting: [], savePolicy: .allKeys, atomically: false)
            for (_, one) in done { _ = try one.get() }
        }
        func delete(_ key: String) async throws {
            do { _ = try await base.deleteRecord(withID: id(key)) } catch let e as CKError where e.code == .unknownItem {}
        }
    }
#endif
