/// When a car waits. Everybody waits for a pram, in every lane, from the moment Dad reaches the kerb.
public enum GiveWay {
    /// The middle of a car is at `q` and it faces `way`. `long` is its length, `me` is Dad.
    public static func stops(
        _ q: SIMD2<Float>, _ way: SIMD2<Float>, long: Float, for me: SIMD2<Float>, crossing: Bool
    ) -> Bool {
        let d = me - q
        let ahead = d.x * way.x + d.y * way.y
        let aside = abs(d.x * way.y - d.y * way.x)
        guard ahead > 0, ahead < (crossing ? 22 : 16) else { return false }
        if aside < 3.2 { return true }
        // another lane. A car already alongside goes on, so that nobody stops across his path
        return crossing && aside < 11 && ahead > long / 2 + 1.5
    }

    /// How far the pram is from the side of a car, in metres. Less than nothing is too near.
    public static func room(_ p: SIMD2<Float>, _ q: SIMD2<Float>, _ way: SIMD2<Float>, long: Float) -> Float {
        let (_, off) = near(p, q, way, long: long)
        return (off.x * off.x + off.y * off.y).squareRoot() - skin(long)
    }

    /// Where the pram goes when a car is in the way: round it, never through it. `go` is the way that it is heading.
    public static func round(
        _ p: SIMD2<Float>, _ go: SIMD2<Float>, _ q: SIMD2<Float>, _ way: SIMD2<Float>, long: Float
    ) -> SIMD2<Float> {
        let (spine, off) = near(p, q, way, long: long)
        let far = (off.x * off.x + off.y * off.y).squareRoot()
        guard far < skin(long) else { return p }
        var out = far > 0.01 ? off / far : SIMD2(way.y, -way.x)
        // a touch to the side that he is heading for, so that nobody stands nose to nose with a bonnet all afternoon
        let along = SIMD2(-out.y, out.x)
        out += along * (along.x * go.x + along.y * go.y < 0 ? -0.05 : 0.05)
        return spine + out / (out.x * out.x + out.y * out.y).squareRoot() * skin(long)
    }

    /// The nearest point on the middle line of a car, and the way from there to `p`.
    private static func near(
        _ p: SIMD2<Float>, _ q: SIMD2<Float>, _ way: SIMD2<Float>, long: Float
    ) -> (SIMD2<Float>, SIMD2<Float>) {
        let d = p - q
        let end = long / 2 - half(long)
        let spine = q + way * max(-end, min(end, d.x * way.x + d.y * way.y))
        return (spine, p - spine)
    }
    private static func half(_ long: Float) -> Float { long > 8 ? 1.3 : 0.95 }
    /// Half the width of the car, and room for the pram.
    private static func skin(_ long: Float) -> Float { half(long) + 0.75 }
}
