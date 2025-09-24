import Foundation
import SwiftUI
import SwiftData

@Observable
final class IELTSSessionManager {
    var currentSession: IELTSSession?
    var currentPart: IELTSPartType = .part1
    var currentTopic: String = ""
    var currentQuestions: [String] = []
    var currentTopicCard: TopicCard?

    var elapsedTime: TimeInterval = 0
    var partTimer: Timer?
    var sessionTimer: Timer?

    private let modelContext: ModelContext

    var partDurations: [IELTSPartType: TimeInterval] = [
        .part1: 300,
        .part2: 240,
        .part3: 300
    ]

    var preparationTime: TimeInterval = 60

    var isPreparationPhase: Bool = false
    var preparationTimeRemaining: TimeInterval = 0

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func startNewSession() {
        let session = IELTSSession()
        modelContext.insert(session)
        currentSession = session

        currentPart = .part1
        elapsedTime = 0

        startPart1()
        startSessionTimer()
    }

    func startPart1() {
        guard let session = currentSession else { return }

        let topic = IELTSQuestionBank.part1Topics.randomElement() ?? "Work and Studies"
        let questions = IELTSQuestionBank.part1Questions[topic] ?? []

        currentTopic = topic
        currentQuestions = questions

        let part = IELTSPart(partNumber: 1, topic: topic, questions: questions)
        part.session = session
        modelContext.insert(part)

        currentPart = .part1
        startPartTimer(duration: partDurations[.part1] ?? 300)
    }

    func startPart2() {
        guard let session = currentSession else { return }

        let topicCard = IELTSQuestionBank.part2TopicCards.randomElement()
        currentTopicCard = topicCard

        let part = IELTSPart(
            partNumber: 2,
            topic: topicCard?.title ?? "Describe something",
            questions: topicCard?.bulletPoints ?? []
        )
        part.session = session
        modelContext.insert(part)

        currentPart = .part2
        isPreparationPhase = true
        preparationTimeRemaining = preparationTime

        startPreparationTimer()
    }

    func startPart3() {
        guard let session = currentSession else { return }

        let topic = IELTSQuestionBank.part3FollowUpQuestions.keys.randomElement() ?? "Society"
        let questions = IELTSQuestionBank.part3FollowUpQuestions[topic] ?? []

        currentTopic = topic
        currentQuestions = questions

        let part = IELTSPart(partNumber: 3, topic: topic, questions: questions)
        part.session = session
        modelContext.insert(part)

        currentPart = .part3
        startPartTimer(duration: partDurations[.part3] ?? 300)
    }

    private func startPreparationTimer() {
        partTimer?.invalidate()
        partTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.preparationTimeRemaining -= 1

            if self.preparationTimeRemaining <= 0 {
                self.isPreparationPhase = false
                self.partTimer?.invalidate()
                self.startPartTimer(duration: self.partDurations[.part2] ?? 240)
            }
        }
    }

    private func startPartTimer(duration: TimeInterval) {
        elapsedTime = 0
        partTimer?.invalidate()

        partTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1

            if self.elapsedTime >= duration {
                self.moveToNextPart()
            }
        }
    }

    private func startSessionTimer() {
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let session = self.currentSession else { return }
            session.totalDuration += 1
        }
    }

    func moveToNextPart() {
        partTimer?.invalidate()

        switch currentPart {
        case .part1:
            startPart2()
        case .part2:
            startPart3()
        case .part3:
            endSession()
        }
    }

    func endSession() {
        partTimer?.invalidate()
        sessionTimer?.invalidate()

        currentSession?.isCompleted = true
        currentSession?.currentPart = 3

        try? modelContext.save()

        currentSession = nil
        currentPart = .part1
        elapsedTime = 0
    }

    func addTranscript(speaker: SpeakerType, text: String) {
        guard let session = currentSession else { return }

        let transcript = Transcript(speaker: speaker, text: text)
        transcript.session = session
        modelContext.insert(transcript)

        try? modelContext.save()
    }

    func getCurrentQuestion() -> String {
        if isPreparationPhase {
            return "You have 1 minute to prepare. You can make notes if you wish."
        }

        switch currentPart {
        case .part1, .part3:
            let index = min(Int(elapsedTime) / 30, currentQuestions.count - 1)
            return currentQuestions[safe: index] ?? "Tell me more about that."
        case .part2:
            return currentTopicCard?.title ?? "Describe something interesting"
        }
    }

    var timeRemainingText: String {
        if isPreparationPhase {
            let mins = Int(preparationTimeRemaining) / 60
            let secs = Int(preparationTimeRemaining) % 60
            return String(format: "Preparation: %02d:%02d", mins, secs)
        }

        let duration = partDurations[currentPart] ?? 300
        let remaining = duration - elapsedTime
        let mins = Int(remaining) / 60
        let secs = Int(remaining) % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}