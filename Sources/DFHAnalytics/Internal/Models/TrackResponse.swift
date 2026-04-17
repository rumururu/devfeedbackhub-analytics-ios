import Foundation

struct TrackResponse {
    let success: Bool
    let eventsAccepted: Int
    let testerMatched: Bool
    let goalCompleted: Bool
    let goalName: String?
    let creditsAwarded: Int?
    let isPreview: Bool
    let goalsCompletedCount: Int
    let bonusAwarded: Bool
    let bonusCredits: Int?
    let allGoalsCompleted: Bool
    let recurringProgress: [RecurringProgressItem]

    init(json: [String: Any]) {
        success = json["success"] as? Bool ?? false
        eventsAccepted = json["events_accepted"] as? Int ?? 0
        testerMatched = json["tester_matched"] as? Bool ?? false
        goalCompleted = json["goal_completed"] as? Bool ?? false
        goalName = json["goal_name"] as? String
        creditsAwarded = json["credits_awarded"] as? Int
        isPreview = json["is_preview"] as? Bool ?? false
        goalsCompletedCount = json["goals_completed_count"] as? Int ?? 0
        bonusAwarded = json["bonus_awarded"] as? Bool ?? false
        bonusCredits = json["bonus_credits"] as? Int
        allGoalsCompleted = json["all_goals_completed"] as? Bool ?? false

        if let arr = json["recurring_progress"] as? [[String: Any]] {
            recurringProgress = arr.map { RecurringProgressItem(json: $0) }
        } else {
            recurringProgress = []
        }
    }
}

struct RecurringProgressItem {
    let eventName: String
    let completedToday: Bool
    let creditsAwarded: Int
    let periodsCompleted: Int
    let targetCount: Int
    let allPeriodsCompleted: Bool
    let bonusAwarded: Bool
    let bonusCredits: Int

    init(json: [String: Any]) {
        eventName = json["event_name"] as? String ?? ""
        completedToday = json["completed_today"] as? Bool ?? false
        creditsAwarded = json["credits_awarded"] as? Int ?? 0
        periodsCompleted = json["periods_completed"] as? Int ?? 0
        targetCount = json["target_count"] as? Int ?? 0
        allPeriodsCompleted = json["all_periods_completed"] as? Bool ?? false
        bonusAwarded = json["bonus_awarded"] as? Bool ?? false
        bonusCredits = json["bonus_credits"] as? Int ?? 0
    }
}
