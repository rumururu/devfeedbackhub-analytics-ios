import Foundation

final class ApiClient {

    private static let baseURL = URL(string: "https://jnegmedjmnmhlgeybiri.supabase.co/functions/v1/track-analytics")!
    private static let timeoutInterval: TimeInterval = 10

    func sendEvents(
        requestId: String,
        deviceId: String,
        events: [TrackEvent],
        completion: @escaping (Result<TrackResponse, Error>) -> Void
    ) {
        let payload: [String: Any] = [
            "request_id": requestId,
            "device_id": deviceId,
            "events": events.map { $0.toDict() }
        ]

        guard let body = try? JSONSerialization.data(withJSONObject: payload) else {
            completion(.failure(DFHError.serializationFailed))
            return
        }

        var request = URLRequest(url: Self.baseURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        request.timeoutInterval = Self.timeoutInterval

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200,
                  let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(.failure(DFHError.invalidResponse))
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
