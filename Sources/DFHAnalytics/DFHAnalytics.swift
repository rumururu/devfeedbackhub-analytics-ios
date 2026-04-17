import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Lightweight analytics SDK for DevFeedbackHub.
///
/// Initialize once, then call `track(_:)` anywhere in your app.
///
/// ```swift
/// // In AppDelegate or @main
/// DFHAnalytics.initialize(requestId: "YOUR_REQUEST_ID")
///
/// // Track events
/// DFHAnalytics.track("app_open")
/// DFHAnalytics.track("purchase", data: ["item": "premium"])
/// ```
public final class DFHAnalytics {

    // MARK: - Public Types

    public typealias GoalCompletedHandler = (_ goalName: String, _ credits: Int) -> Void
    public typealias RecurringProgressHandler = (_ goalName: String, _ periodsCompleted: Int, _ targetCount: Int) -> Void

    // MARK: - Properties

    private static var shared: DFHAnalytics?

    private let requestId: String
    private let deviceId: String
    private let sessionId: String
    private let debug: Bool
    private let onGoalCompleted: GoalCompletedHandler?
    private let onRecurringProgress: RecurringProgressHandler?

    private let apiClient = ApiClient()
    private var eventQueue: [TrackEvent] = []
    private let queueLock = NSLock()
    private var flushTimer: Timer?

    private static let flushInterval: TimeInterval = 5.0
    private static let maxBatchSize = 20

    // MARK: - Initialization

    private init(
        requestId: String,
        deviceId: String,
        sessionId: String,
        debug: Bool,
        onGoalCompleted: GoalCompletedHandler?,
        onRecurringProgress: RecurringProgressHandler?
    ) {
        self.requestId = requestId
        self.deviceId = deviceId
        self.sessionId = sessionId
        self.debug = debug
        self.onGoalCompleted = onGoalCompleted
        self.onRecurringProgress = onRecurringProgress
    }

    /// Initialize the analytics SDK.
    ///
    /// - Parameters:
    ///   - requestId: Your DevFeedbackHub request ID (from the dashboard).
    ///   - deviceId: Optional device identifier. Uses `identifierForVendor` if not provided.
    ///   - onGoalCompleted: Called when a one-time reward goal is completed.
    ///   - onRecurringProgress: Called when recurring goal daily progress is made.
    ///   - debug: Enable debug logging (default: true).
    public static func initialize(
        requestId: String,
        deviceId: String? = nil,
        onGoalCompleted: GoalCompletedHandler? = nil,
        onRecurringProgress: RecurringProgressHandler? = nil,
        debug: Bool = true
    ) {
        let resolvedDeviceId = deviceId ?? generateDeviceId()
        let sessionId = UUID().uuidString.prefix(16).lowercased()

        let instance = DFHAnalytics(
            requestId: requestId,
            deviceId: resolvedDeviceId,
            sessionId: String(sessionId),
            debug: debug,
            onGoalCompleted: onGoalCompleted,
            onRecurringProgress: onRecurringProgress
        )

        shared = instance
        instance.startFlushTimer()
        instance.log("Initialized (request: \(requestId), device: \(resolvedDeviceId))")
    }

    /// Track an event.
    ///
    /// - Parameters:
    ///   - eventName: Event name (must match your dashboard config).
    ///   - data: Optional additional event data.
    ///   - screenName: Optional screen name where the event occurred.
    public static func track(_ eventName: String, data: [String: Any]? = nil, screenName: String? = nil) {
        guard let instance = shared else {
            print("DFHAnalytics: ERROR: Not initialized. Call DFHAnalytics.initialize() first.")
            return
        }

        let event = TrackEvent(
            eventName: eventName,
            screenName: screenName,
            eventData: data,
            sessionId: instance.sessionId,
            timestamp: ISO8601DateFormatter().string(from: Date())
        )

        instance.queueLock.lock()
        instance.eventQueue.append(event)
        let shouldFlush = instance.eventQueue.count >= DFHAnalytics.maxBatchSize
        instance.queueLock.unlock()

        if shouldFlush {
            instance.flush()
        }
    }

    /// Manually flush all queued events.
    public static func flush() {
        shared?.flush()
    }

    /// Dispose the SDK and flush remaining events.
    public static func dispose() {
        shared?.flushTimer?.invalidate()
        shared?.flushTimer = nil
        shared?.flush()
        shared?.log("Disposed")
        shared = nil
    }

    // MARK: - Private

    private func startFlushTimer() {
        DispatchQueue.main.async { [weak self] in
            self?.flushTimer = Timer.scheduledTimer(withTimeInterval: DFHAnalytics.flushInterval, repeats: true) { [weak self] _ in
                self?.queueLock.lock()
                let hasEvents = !(self?.eventQueue.isEmpty ?? true)
                self?.queueLock.unlock()
                if hasEvents {
                    self?.flush()
                }
            }
        }
    }

    private func flush() {
        queueLock.lock()
        guard !eventQueue.isEmpty else {
            queueLock.unlock()
            return
        }
        let events = eventQueue
        eventQueue.removeAll()
        queueLock.unlock()

        apiClient.sendEvents(requestId: requestId, deviceId: deviceId, events: events) { [weak self] result in
            switch result {
            case .success(let response):
                self?.log("Events sent: \(response.eventsAccepted)")
                self?.log("  tester_matched: \(response.testerMatched)")

                if response.goalCompleted, let goalName = response.goalName {
                    self?.log("  goal_completed: true (\(goalName))")
                    self?.log("  credits_awarded: \(response.creditsAwarded ?? 0)")
                    if !response.isPreview {
                        self?.onGoalCompleted?(goalName, response.creditsAwarded ?? 0)
                    }
                }

                for rp in response.recurringProgress {
                    if rp.completedToday {
                        self?.log("  recurring: \(rp.eventName) (\(rp.periodsCompleted)/\(rp.targetCount))")
                        self?.onRecurringProgress?(rp.eventName, rp.periodsCompleted, rp.targetCount)
                    }
                    if rp.allPeriodsCompleted {
                        self?.log("  recurring COMPLETE: \(rp.eventName) (bonus: \(rp.bonusCredits))")
                    }
                }

            case .failure(let error):
                self?.log("ERROR: \(error.localizedDescription)")
                // Re-queue on failure
                self?.queueLock.lock()
                self?.eventQueue.insert(contentsOf: events, at: 0)
                self?.queueLock.unlock()
            }
        }
    }

    private static func generateDeviceId() -> String {
        #if canImport(UIKit) && !os(watchOS)
        if let id = UIDevice.current.identifierForVendor?.uuidString {
            return id
        }
        #endif
        return UUID().uuidString
    }

    private func log(_ message: String) {
        if debug {
            print("DFHAnalytics: \(message)")
        }
    }
}
