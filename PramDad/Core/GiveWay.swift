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
}
