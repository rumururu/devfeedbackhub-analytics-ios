import Foundation

struct TrackEvent {
    let eventName: String
    let screenName: String?
    let eventData: [String: Any]?
    let sessionId: String?
    let timestamp: String

    func toDict() -> [String: Any] {
        var dict: [String: Any] = [
            "event_name": eventName,
            "timestamp": timestamp
        ]
        if let screenName = screenName { dict["screen_name"] = screenName }
        if let eventData = eventData { dict["event_data"] = eventData }
        if let sessionId = sessionId { dict["session_id"] = sessionId }
        return dict
    }
}
