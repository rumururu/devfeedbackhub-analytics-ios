import XCTest
@testable import DFHAnalytics

final class RetryPolicyTests: XCTestCase {

    func testPermanentFailuresAreNotRetried() {
        // These keep failing for the same payload: retrying only grows the queue.
        for code in [400, 401, 403, 404, 422] {
            XCTAssertTrue(
                RetryPolicy.isPermanentFailure(statusCode: code),
                "\(code) should be permanent"
            )
        }
    }

    func testTransientFailuresAreRetried() {
        for code in [429, 500, 502, 503, 504] {
            XCTAssertFalse(
                RetryPolicy.isPermanentFailure(statusCode: code),
                "\(code) should be transient"
            )
        }
    }

    func testBackoffDoublesThenCaps() {
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 1), 5.0)
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 2), 10.0)
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 3), 20.0)
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 4), 40.0)
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 10), 300.0)
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 99), 300.0)
    }

    func testZeroFailuresMeansNoWait() {
        XCTAssertEqual(RetryPolicy.backoff(consecutiveFailures: 0), 0)
    }
}
