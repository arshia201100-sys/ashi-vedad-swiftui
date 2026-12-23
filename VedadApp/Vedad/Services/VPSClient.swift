import Foundation

struct VPSStateResponse: Decodable {
    let teams: [VPSTeamDTO]
    let users: [VPSUserDTO]
    let messages: [VPSMessageDTO]
}

struct VPSTeamDTO: Decodable {
    let id: Int
    let name: String
    let bio: String
    let invite_code: String
}

struct VPSUserDTO: Decodable {
    let id: String
    let username: String
    let display_name: String
    let bio: String
    let accent_hex: String
    let is_verified: Bool
    let verification_requested: Bool
    let role: String
    let status: String
    let custom_rank: String
    let team_id: Int
    let last_seen: String
}

struct VPSMessageDTO: Decodable {
    let id: String
    let team_id: Int
    let sender_id: String
    let sender_name: String
    let sender_role: String
    let sender_verified: Bool
    let sender_rank: String
    let is_announcement: Bool
    let text: String
    let created_at: String
}

@MainActor
final class VPSClient {
    private var baseURL: String
    private var socketTask: URLSessionWebSocketTask?
    private var onEvent: ((String, Data) -> Void)?

    init(baseURL: String) {
        self.baseURL = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    func updateBaseURL(_ newURL: String) {
        baseURL = newURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    func fetchState() async throws -> VPSStateResponse {
        guard let url = URL(string: "\(baseURL)/api/state") else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(VPSStateResponse.self, from: data)
    }

    func postJSON(path: String, body: [String: Any]) async throws -> Data {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 10
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    func connectWebSocket(onEvent: @escaping (String, Data) -> Void) {
        self.onEvent = onEvent
        disconnectWebSocket()

        let wsBase = baseURL
            .replacingOccurrences(of: "https://", with: "wss://")
            .replacingOccurrences(of: "http://", with: "ws://")
        guard let url = URL(string: "\(wsBase)/ws") else { return }

        let task = URLSession.shared.webSocketTask(with: url)
        self.socketTask = task
        task.resume()
        listenLoop()
    }

    func disconnectWebSocket() {
        socketTask?.cancel(with: .goingAway, reason: nil)
        socketTask = nil
    }

    private func listenLoop() {
        guard let task = socketTask else { return }
        task.receive { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case .success(let message):
                    if case .string(let text) = message,
                       let data = text.data(using: .utf8),
                       let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let type = obj["type"] as? String {
                        self.onEvent?(type, data)
                    }
                    self.listenLoop()
                case .failure:
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    self.listenLoop()
                }
            }
        }
    }
}
