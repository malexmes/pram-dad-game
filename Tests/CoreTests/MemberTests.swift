import XCTest

@testable import PramDadCore

final class MemberTests: XCTestCase {
    func testOneSmallSummary() throws {
        var m = Member(key: "abc", age: "35 to 44", gender: "Man")
        m.finished(50)  // nothing has begun, so nothing happens
        XCTAssertEqual(m.plays, [:])
        m.began("day 1")
        m.spent(290)
        m.finished(81)
        m.laughed("Out loud")
        m.began("day 1")
        m.finished(60)
        m.began("day 2")
        m.stopped()
        m.began("all at once")  // gave up on day 2
        XCTAssertEqual(m.plays["day 1"]?.tries, 2)
        XCTAssertEqual(m.plays["day 1"]?.finished, 2)
        XCTAssertEqual(m.plays["day 1"]?.best, 81)
        XCTAssertEqual(m.plays["day 1"]?.minutes, 5)
        XCTAssertEqual(m.plays["day 1"]?.laugh, "Out loud")
        XCTAssertEqual(m.plays["day 2"]?.finished, 0)
        XCTAssertEqual(m.plays["day 2"]?.stopped, 1)
        XCTAssertEqual(try JSONDecoder().decode(Member.self, from: JSONEncoder().encode(m)), m)
    }
    func testThereIsNoAgeGroupUnder18() { XCTAssertFalse(Member.ages.contains { $0.contains("Under") }) }
}
