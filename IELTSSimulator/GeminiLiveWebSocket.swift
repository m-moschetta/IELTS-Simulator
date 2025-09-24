import Foundation
import Combine

final class GeminiLiveWebSocket: NSObject, ObservableObject {
    @Published var receivedText: String = ""
    @Published var isConnected: Bool = false

    private var webSocketTask: URLSessionWebSocketTask?
    private let apiKey = "AIzaSyCU1CqGjZO12MdCEVG5qVUEEXPk2I5AsEE"
    private let modelName = "gemini-2.0-flash-exp"

    private lazy var urlSession: URLSession = {
        URLSession(configuration: .default, delegate: self, delegateQueue: OperationQueue())
    }()

    func connect() {
        let urlString = "wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1alpha.GenerativeService.BidiGenerateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            print("[WebSocket] Invalid URL")
            return
        }

        print("[WebSocket] Connecting to: \(urlString)")
        webSocketTask = urlSession.webSocketTask(with: url)
        webSocketTask?.resume()
    }

    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        DispatchQueue.main.async {
            self.isConnected = false
        }
    }

    private func sendSetupMessage() {
        let setup: [String: Any] = [
            "setup": [
                "model": "models/\(modelName)",
                "generation_config": [
                    "response_modalities": ["TEXT"],
                    "speech_config": [
                        "voice_config": [
                            "prebuilt_voice_config": [
                                "voice_name": "Puck"
                            ]
                        ]
                    ]
                ],
                "system_instruction": [
                    "parts": [
                        [
                            "text": """
                            You are an IELTS speaking examiner. Your role is to:
                            1. Listen carefully to the candidate's responses
                            2. Provide constructive feedback on fluency, vocabulary, grammar, and pronunciation
                            3. Ask relevant follow-up questions to continue the conversation
                            4. Be encouraging and professional
                            5. Keep responses concise and clear
                            """
                        ]
                    ]
                ]
            ]
        ]

        sendMessage(setup)
    }

    func sendAudioChunk(_ audioData: Data) {
        let base64Audio = audioData.base64EncodedString()
        let message: [String: Any] = [
            "realtime_input": [
                "media_chunks": [
                    [
                        "mime_type": "audio/pcm;rate=16000",
                        "data": base64Audio
                    ]
                ]
            ]
        ]
        sendMessage(message)
    }

    private func sendMessage(_ dictionary: [String: Any]) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: dictionary),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            print("[WebSocket] Failed to serialize message")
            return
        }

        print("[WebSocket] Sending message: \(jsonString.prefix(200))...")

        let message = URLSessionWebSocketTask.Message.string(jsonString)
        webSocketTask?.send(message) { error in
            if let error = error {
                print("[WebSocket] Send error: \(error.localizedDescription)")
            } else {
                print("[WebSocket] Message sent successfully")
            }
        }
    }

    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self?.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self?.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                self?.receiveMessage()

            case .failure(let error):
                print("[WebSocket] Receive error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self?.isConnected = false
                }
            }
        }
    }

    private func handleMessage(_ text: String) {
        guard let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }

        if let serverContent = json["serverContent"] as? [String: Any],
           let modelTurn = serverContent["modelTurn"] as? [String: Any],
           let parts = modelTurn["parts"] as? [[String: Any]] {
            for part in parts {
                if let text = part["text"] as? String {
                    DispatchQueue.main.async {
                        self.receivedText += text
                    }
                }
            }
        }

        if let setupComplete = json["setupComplete"] as? [String: Any] {
            print("[WebSocket] Setup complete: \(setupComplete)")
        }
    }
}

extension GeminiLiveWebSocket: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("[WebSocket] Connected successfully")
        DispatchQueue.main.async {
            self.isConnected = true
        }

        sendSetupMessage()
        receiveMessage()
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        let reasonString = reason.flatMap { String(data: $0, encoding: .utf8) } ?? "No reason"
        print("[WebSocket] Disconnected - Code: \(closeCode.rawValue), Reason: \(reasonString)")
        DispatchQueue.main.async {
            self.isConnected = false
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error = error {
            print("[WebSocket] Error: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.isConnected = false
            }
        }
    }
}