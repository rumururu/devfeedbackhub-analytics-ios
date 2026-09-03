# DevFeedbackHub Analytics SDK for iOS

Track tester behavior in your iOS app for
[DevFeedbackHub](https://mkideabox.com/app/devfeedbackhub).

## ⚠️ iOS cannot earn credits

DevFeedbackHub runs closed tests on **Android**, and the server matches a tester
by Android device id (`users.device_id`, filled with `Settings.Secure.ANDROID_ID`).
An iOS device has no such id, so responses always come back with
`tester_matched: false`:

- events **are** recorded for your own analysis, but
- **no goal completion and no credit reward can fire.**

Use this SDK to instrument an iOS build for your own numbers. For rewards, use
the [Android](https://github.com/rumururu/devfeedbackhub-analytics) or
[Flutter](https://pub.dev/packages/devfeedbackhub_analytics) SDK.

## Install

Swift Package Manager - in Xcode, File → Add Package Dependencies:

```
https://github.com/rumururu/devfeedbackhub-analytics-ios
```

Version `1.1.0` or later. Earlier versions never reached the server (see
CHANGELOG).

CocoaPods:

```ruby
pod 'DFHAnalytics', '~> 1.1'
```

## Usage

```swift
import DFHAnalytics

DFHAnalytics.initialize(
    requestId: "YOUR_REQUEST_ID",
    onGoalCompleted: { goal, credits in
        print("\(goal) done! +\(credits) credits")
    }
)

DFHAnalytics.track("login")
DFHAnalytics.track("purchase", data: ["item": "premium"], screenName: "shop")
```

Events are batched and sent every 5 seconds, or immediately once 20 accumulate.
`DFHAnalytics.flush()` sends right away; `DFHAnalytics.dispose()` flushes and
tears down.

## Logging

Logging follows the build configuration (`#if DEBUG`), so release builds stay
quiet. Pass `debug: true` to force it on.

## Behavior notes

- The queue is bounded at 200 events; the oldest are dropped past that.
- Responses of 400/401/403/404/422 are permanent - the batch is dropped instead
  of being retried forever.
- Other failures (429/5xx/network) are retried with exponential backoff, 5s
  doubling up to 5 minutes.

## License

MIT
