## 1.1.0

### Fixed

- **Authorization (critical).** Requests carried no auth header, so the
  `track-analytics` endpoint rejected every call at the Supabase gateway with
  `401 UNAUTHORIZED_NO_AUTH_HEADER` before the function ever ran. No event sent
  by this SDK had ever reached the server. The project's public anon key is now
  sent as `apikey` / `Authorization`.
- **Unbounded retry queue.** Every failure was re-queued, including permanent
  ones, so a persistent 401 grew the queue on each 5-second flush. Permanent
  failures (400/401/403/404/422) are now dropped; transient failures back off
  exponentially up to 5 minutes, and the queue is bounded at 200 events.
- **Unstable fallback device id.** When `identifierForVendor` was unavailable a
  fresh UUID was generated on every launch. The fallback is now persisted in
  `UserDefaults`.

### Changed

- `debug` now defaults to the build configuration (`#if DEBUG`) instead of
  `true`, so release builds stay quiet. Pass `debug: true` to force it on.
- `ApiClient` reports the HTTP status code instead of collapsing every non-200
  into a generic error.

### Added

- Debug log noting `tester_matched: false`, the usual cause of "no credits".
- README documenting that **iOS cannot earn credits** - DevFeedbackHub matches
  testers by Android device id.

## 1.0.0

- Initial release.
