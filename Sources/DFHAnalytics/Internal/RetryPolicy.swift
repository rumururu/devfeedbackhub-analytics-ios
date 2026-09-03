import Foundation

/// How the SDK reacts to a failed delivery.
///
/// Retrying a permanently failing request is worse than dropping it: the queue
/// grows on every flush and never drains.
enum RetryPolicy {

    /// Status codes that will keep failing for the same payload.
    private static let permanent: Set<Int> = [400, 401, 403, 404, 422]

    static func isPermanentFailure(statusCode: Int) -> Bool {
        permanent.contains(statusCode)
    }

    /// Exponential backoff: 5s, 10s, 20s, 40s ... capped at 5 minutes.
    /// - Parameter consecutiveFailures: how many flushes failed in a row (>= 1).
    static func backoff(consecutiveFailures: Int, base: TimeInterval = 5.0) -> TimeInterval {
        guard consecutiveFailures >= 1 else { return 0 }
        let exponent = min(consecutiveFailures - 1, 20)
        return min(base * pow(2.0, Double(exponent)), 300.0)
    }
}
