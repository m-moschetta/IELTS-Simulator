import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @StateObject private var gemini = GeminiLiveWebSocket()
    @State private var sessionManager: IELTSSessionManager?

    private let audioManager = AudioManager()
    private let audioEngine = RealTimeAudioEngine()

    @State private var isRunning = false
    @State private var micGranted = false
    @State private var log: [String] = []
    @State private var isStarting = false

    var body: some View {
        VStack(spacing: 16) {
            Text("IELTS Speaking Simulator")
                .font(.title2)
                .fontWeight(.bold)

            if let manager = sessionManager, manager.currentSession != nil {
                examView(manager: manager)
            } else {
                homeView
            }

            Spacer()
        }
        .padding()
        .onAppear {
            sessionManager = IELTSSessionManager(modelContext: modelContext)

            audioEngine.onAudioBuffer = { data in
                gemini.sendAudioChunk(data)
            }
        }
    }

    @ViewBuilder
    private var homeView: some View {
        VStack(spacing: 24) {
            Image(systemName: "mic.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Ready to practice IELTS Speaking?")
                .font(.headline)

            Text("This simulator will guide you through all 3 parts of the IELTS Speaking test with AI-powered feedback.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Button(action: startExam) {
                HStack {
                    Image(systemName: "play.circle.fill")
                    Text("Start Full Mock Exam")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .cornerRadius(12)
            }
            .disabled(!micGranted)

            if !micGranted {
                Button("Grant Microphone Permission") {
                    requestMic()
                }
                .foregroundColor(.orange)
            }
        }
    }

    @ViewBuilder
    private func examView(manager: IELTSSessionManager) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Part \(manager.currentPart.rawValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(manager.currentTopic.isEmpty ? "IELTS Speaking" : manager.currentTopic)
                        .font(.headline)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(gemini.isConnected ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                        Text(gemini.isConnected ? "Live" : "Offline")
                            .font(.caption2)
                    }

                    Text(manager.timeRemainingText)
                        .font(.system(.title3, design: .monospaced))
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)

            if manager.currentPart == .part2 && manager.currentTopicCard != nil {
                topicCardView(card: manager.currentTopicCard!)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Current Question")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(manager.getCurrentQuestion())
                    .font(.body)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("AI Response")
                    .font(.caption)
                    .foregroundColor(.secondary)

                ScrollView {
                    Text(gemini.receivedText.isEmpty ? "Listening..." : gemini.receivedText)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 120)
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(8)
            }

            HStack(spacing: 12) {
                Button(action: { manager.moveToNextPart() }) {
                    HStack {
                        Image(systemName: "forward.fill")
                        Text("Next Part")
                    }
                    .font(.subheadline)
                }
                .buttonStyle(.bordered)

                Spacer()

                Button(action: stopExam) {
                    HStack {
                        Image(systemName: "stop.circle.fill")
                        Text("End Exam")
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }

            if !log.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(log.suffix(5), id: \.self) { line in
                            Text(line)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .frame(height: 60)
            }
        }
    }

    @ViewBuilder
    private func topicCardView(card: TopicCard) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Topic Card")
                .font(.caption)
                .foregroundColor(.secondary)

            Text(card.title)
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(card.bulletPoints, id: \.self) { point in
                    HStack(alignment: .top) {
                        Text("•")
                        Text(point)
                            .font(.subheadline)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }

    private func requestMic() {
        AudioPermissionManager.requestMicrophonePermission { granted in
            Task { @MainActor in
                micGranted = granted
                log.append("Microphone: \(granted ? "granted" : "denied")")
            }
        }
    }

    private func startExam() {
        guard micGranted else {
            log.append("Grant microphone permission first")
            return
        }
        guard !isStarting && !isRunning else { return }

        isStarting = true
        do {
            try audioManager.configureAudioSession()
            sessionManager?.startNewSession()
            gemini.connect()
            try audioEngine.startCapturing()
            isRunning = true
            isStarting = false
            log.append("Exam started")
        } catch {
            isStarting = false
            log.append("Error: \(error.localizedDescription)")
        }
    }

    private func stopExam() {
        isStarting = false
        audioEngine.stopCapturing()
        gemini.disconnect()
        sessionManager?.endSession()
        do {
            try audioManager.deactivateAudioSession()
        } catch {
            log.append("Deactivation error: \(error.localizedDescription)")
        }
        isRunning = false
        log.append("Exam ended")
    }
}

#Preview {
    ContentView()
        .modelContainer(for: IELTSSession.self, inMemory: true)
}