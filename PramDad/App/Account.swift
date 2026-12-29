import AuthenticationServices
import CryptoKit
import SwiftUI

/// Where the summary goes: a private corner of Apple's CloudKit in the finished game, and nowhere at all in a test.
protocol Desk {
    func find(_ key: String) async throws -> [String: Member.Tally]?  // nil when there is no account
    func send(_ m: Member) async throws
    func delete(_ key: String) async throws
}
struct NoDesk: Desk {
    func find(_ key: String) async throws -> [String: Member.Tally]? { [:] }
    func send(_ m: Member) async throws {}
    func delete(_ key: String) async throws {}
}

/// The sign-in, which nobody has to use. It is left out of the app until the ACCOUNT switch is on (docs/ACCOUNT.md).
@MainActor final class Account: ObservableObject {
    static let shared = Account()
    static let policy = URL(string: "https://github.com/malexmes/pram-dad-game/blob/main/docs/PRIVACY.md")
    private struct Page: Codable { var member: Member?, user = "", awake = false }
    @Published private var page: Page
    @Published var trouble: String?
    @Published private(set) var busy = false
    private let desk: Desk, file: URL
    var member: Member? { page.member }

    nonisolated static var offered: Bool {
        #if ACCOUNT
            return true
        #elseif targetEnvironment(simulator)
            return ProcessInfo.processInfo.arguments.contains("-account")
        #else
            return false
        #endif
    }
    private init() {
        file = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(
            "account.json")
        #if ACCOUNT
            desk = CloudDesk()
        #else
            desk = NoDesk()
        #endif
        page = (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode(Page.self, from: $0) } ?? Page()
    }
    private func keep() {
        guard let d = try? JSONEncoder().encode(page) else { return }
        try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? d.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    func join(user: String, age: String, gender: String) async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        let key = SHA256.hash(data: Data(("pramdad " + user).utf8)).map { String(format: "%02x", $0) }.joined()
        var m = Member(key: key, age: age, gender: gender)
        do {
            m.plays = try await desk.find(key) ?? [:]
            try await desk.send(m)
            page = Page(member: m, user: user, awake: true)
            keep()
        } catch { trouble = "That didn't go through. Please check you're online and signed in to iCloud, then try again." }
    }
    /// Nothing is taken off the phone until Apple's copy has gone.
    func leave() async -> Bool {
        guard let m = member, !busy else { return false }
        busy = true
        defer { busy = false }
        do {
            try await desk.delete(m.key)
            page = Page()
            keep()
            return true
        } catch {
            trouble = "We couldn't reach Apple to delete it, so nothing has changed yet. Please try again when you're online."
            return false
        }
    }
    /// Everything that is held, in plain text.
    var copy: String {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? e.encode(page.member)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }

    /// Notes something, only for somebody who has joined.
    func note(_ f: (inout Member) -> Void) {
        guard var m = page.member else { return }
        f(&m)
        page.member = m
        keep()
    }
    func woke() {
        guard member != nil else { return }
        if page.awake { note { $0.stopped() } }
        page.awake = true
        keep()
        #if ACCOUNT
            let u = page.user
            Task {
                let s = try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: u)
                if s == .revoked { _ = await leave() } else { await send() }  // they told Apple to stop, so it goes
            }
        #endif
    }
    func slept() {
        guard member != nil else { return }
        page.awake = false
        keep()
        Task { await send() }
    }
    /// With no signal nothing happens, and it goes another time. The game never notices.
    private func send() async {
        guard let m = member, !busy else { return }
        busy = true
        defer { busy = false }
        guard let there = try? await desk.find(m.key) as [String: Member.Tally]?? else { return }
        if there == nil {  // deleted on another phone, so it goes from here as well
            page = Page()
            keep()
        } else {
            try? await desk.send(m)
        }
    }
}
