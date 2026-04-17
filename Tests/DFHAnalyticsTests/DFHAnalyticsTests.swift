import XCTest
@testable import DFHAnalytics

final class DFHAnalyticsTests: XCTestCase {
    override func tearDown() {
        DFHAnalytics.dispose()
        super.tearDown()
    }

    func testInitialize() {
        DFHAnalytics.initialize(requestId: "test-request", debug: false)
        // No crash = success
    }

    func testTrackBeforeInit() {
        // Should not crash, just log error
        DFHAnalytics.track("test_event")
    }

    func testTrackAfterInit() {
        DFHAnalytics.initialize(requestId: "test-request", debug: false)
        DFHAnalytics.track("test_event")
        DFHAnalytics.track("test_event_2", data: ["key": "value"])
    }

    func testDispose() {
        DFHAnalytics.initialize(requestId: "test-request", debug: false)
        DFHAnalytics.track("test_event")
        DFHAnalytics.dispose()
        // After dispose, track should log error
        DFHAnalytics.track("should_fail")
    }

    func testTrackResponseParsing() {
        let json: [String: Any] = [
            "success": true,
            "events_accepted": 2,
            "tester_matched": true,
            "goal_completed": false,
            "is_preview": false,
            "goals_completed_count": 0,
            "bonus_awarded": false,
            "all_goals_completed": false,
            "recurring_progress": [
                [
                    "event_name": "daily_login",
                    "completed_today": true,
                    "credits_awarded": 3,
                    "periods_completed": 5,
                    "target_count": 7,
                    "all_periods_completed": false,
                    "bonus_awarded": false,
                    "bonus_credits": 0
                ]
            ]
        ]

        let response = TrackResponse(json: json)
        XCTAssertTrue(response.success)
        XCTAssertEqual(response.eventsAccepted, 2)
        XCTAssertTrue(response.testerMatched)
        XCTAssertEqual(response.recurringProgress.count, 1)
        XCTAssertEqual(response.recurringProgress[0].eventName, "daily_login")
        XCTAssertTrue(response.recurringProgress[0].completedToday)
        XCTAssertEqual(response.recurringProgress[0].periodsCompleted, 5)
    }
}
