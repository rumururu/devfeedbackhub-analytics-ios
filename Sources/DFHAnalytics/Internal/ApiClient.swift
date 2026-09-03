import Foundation

/// Outcome of one delivery attempt.
enum ApiOutcome {
    case success(TrackResponse)
    /// The server answered, but not with 200.
    case httpError(statusCode: Int, body: String)
    /// The request never completed (offline, timeout, ...).
    case transportError(Error)
}

final class ApiClient {

    private static let baseURL = URL(string: "https://jnegmedjmnmhlgeybiri.supabase.co/functions/v1/track-analytics")!
    private static let timeoutInterval: TimeInterval = 10

    /// Public anon key of the DevFeedbackHub Supabase project.
    ///
    /// Supabase anon keys are meant to ship in clients; the DevFeedbackHub app
    /// carries the same value. Without it the Supabase gateway rejects the
    /// request with 401 before the Edge Function ever runs.
    private static let anonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpuZWdtZWRqbW5taGxnZXliaXJpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDU2MzI2MTEsImV4cCI6MjA2MTIwODYxMX0.LT_tArYdxJy21sNRcEXYI11J19Eg8xRPUO_Uyxq5OIY"

    func sendEvents(
        requestId: String,
        deviceId: String,
        events: [TrackEvent],
        completion: @escaping (ApiOutcome) -> Void
    ) {
        let payload: [String: Any] = [
            "request_id": requestId,
            "device_id": deviceId,
            "events": events.map { $0.toDict() }
        ]

        guard let body = try? JSONSerialization.data(withJSONObject: payload) else {
            completion(.transportError(DFHError.serializationFailed))
            return
        }

        var request = URLRequest(url: Self.baseURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Self.anonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(Self.anonKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = body
        request.timeoutInterval = Self.timeoutInterval

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.transportError(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.transportError(DFHError.invalidResponse))
                return
            }

            let bodyText = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""

            guard httpResponse.statusCode == 200 else {
                completion(.httpError(statusCode: httpResponse.statusCode, body: bodyText))
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(.transportError(DFHError.invalidResponse))
                return
            }

            completion(.success(TrackResponse(json: json)))
        }.resume()
    }
}

enum DFHError: Error, LocalizedError {
    case serializationFailed
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .serializationFailed: return "Failed to serialize request payload"
        case .invalidResponse: return "Invalid response from server"
        }
    }
}
