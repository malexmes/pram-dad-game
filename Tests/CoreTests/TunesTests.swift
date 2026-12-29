import XCTest

@testable import PramDadCore

final class TunesTests: XCTestCase {
    func testTheBandPlaysAndNeverShouts() {
        for (tune, least, most) in [(Tunes.walk(rate: 8000), 55.0, 66.0), (Tunes.lullaby(rate: 8000), 30.0, 38.0)] {
            let seconds = Double(tune.count) / 8000
            let loudest = tune.reduce(0) { max($0, abs($1)) }
            let power = sqrt(tune.reduce(0) { $0 + $1 * $1 } / Float(tune.count))
            XCTAssertTrue(seconds > least && seconds < most, "\(seconds) seconds")
            XCTAssertLessThanOrEqual(loudest, 0.851)
            XCTAssertGreaterThan(power, 0.03)
            // the end joins the beginning without a click
            XCTAssertLessThan(abs(tune[0] - tune[tune.count - 1]), 0.12)
            // and no second is silent
            for k in 0..<Int(seconds) {
                XCTAssertGreaterThan(tune[(k * 8000)..<((k + 1) * 8000)].reduce(0) { max($0, abs($1)) }, 0.02)
            }
        }
    }
}
