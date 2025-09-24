import Foundation
import SwiftData

enum IELTSPartType: Int, Codable {
    case part1 = 1
    case part2 = 2
    case part3 = 3
}

enum SpeakerType: String, Codable {
    case examiner
    case candidate
}

@Model
final class IELTSSession {
    var id: UUID
    var timestamp: Date
    var currentPart: Int
    var isCompleted: Bool
    var totalDuration: TimeInterval

    @Relationship(deleteRule: .cascade, inverse: \IELTSPart.session)
    var parts: [IELTSPart]

    @Relationship(deleteRule: .cascade, inverse: \Transcript.session)
    var transcripts: [Transcript]

    var fluencyScore: Double?
    var lexicalScore: Double?
    var grammarScore: Double?
    var pronunciationScore: Double?

    var overallScore: Double? {
        guard let f = fluencyScore, let l = lexicalScore,
              let g = grammarScore, let p = pronunciationScore else {
            return nil
        }
        return (f + l + g + p) / 4.0
    }

    init(timestamp: Date = Date()) {
        self.id = UUID()
        self.timestamp = timestamp
        self.currentPart = 1
        self.isCompleted = false
        self.totalDuration = 0
        self.parts = []
        self.transcripts = []
    }
}

@Model
final class IELTSPart {
    var id: UUID
    var partNumber: Int
    var topic: String
    var startTime: Date
    var duration: TimeInterval

    @Relationship
    var session: IELTSSession?

    var questions: [String]

    init(partNumber: Int, topic: String, questions: [String] = []) {
        self.id = UUID()
        self.partNumber = partNumber
        self.topic = topic
        self.startTime = Date()
        self.duration = 0
        self.questions = questions
    }
}

@Model
final class Transcript {
    var id: UUID
    var timestamp: Date
    var speaker: String
    var text: String

    @Relationship
    var session: IELTSSession?

    init(speaker: SpeakerType, text: String) {
        self.id = UUID()
        self.timestamp = Date()
        self.speaker = speaker.rawValue
        self.text = text
    }
}

struct IELTSQuestionBank {
    static let part1Topics = [
        "Work and Studies",
        "Hometown",
        "Home and Accommodation",
        "Family and Friends",
        "Hobbies and Interests",
        "Food and Cooking",
        "Travel and Holidays",
        "Technology",
        "Music and Entertainment",
        "Sport and Exercise"
    ]

    static let part1Questions: [String: [String]] = [
        "Work and Studies": [
            "Do you work or are you a student?",
            "What do you study/What is your job?",
            "Why did you choose this field?",
            "What do you enjoy most about it?",
            "What are your future plans regarding work/studies?"
        ],
        "Hometown": [
            "Where are you from?",
            "What do you like about your hometown?",
            "Has your hometown changed much over the years?",
            "Would you like to live there in the future?",
            "What could be improved in your hometown?"
        ],
        "Hobbies and Interests": [
            "What do you like to do in your free time?",
            "How long have you been interested in this?",
            "Is this a popular hobby in your country?",
            "Would you like to try any new hobbies?",
            "How much time do you spend on your hobbies?"
        ],
        "Technology": [
            "How often do you use technology?",
            "What kind of technology do you use most?",
            "How has technology changed your life?",
            "Do you think you use too much technology?",
            "What new technology would you like to try?"
        ]
    ]

    static let part2TopicCards = [
        TopicCard(
            title: "Describe a person who has influenced you",
            bulletPoints: [
                "Who this person is",
                "How you know them",
                "What they have done that influenced you",
                "And explain why they have had such an influence on you"
            ]
        ),
        TopicCard(
            title: "Describe a memorable journey you have made",
            bulletPoints: [
                "Where you went",
                "How you travelled",
                "Why you went on this journey",
                "And explain why it was memorable"
            ]
        ),
        TopicCard(
            title: "Describe a skill you would like to learn",
            bulletPoints: [
                "What skill it is",
                "How you would learn it",
                "Why you want to learn this skill",
                "And explain how learning it would benefit you"
            ]
        ),
        TopicCard(
            title: "Describe an important decision you have made",
            bulletPoints: [
                "What the decision was",
                "When you made it",
                "How you made the decision",
                "And explain why it was important"
            ]
        )
    ]

    static let part3FollowUpQuestions: [String: [String]] = [
        "Education": [
            "How has education changed in your country?",
            "What role should technology play in education?",
            "Do you think everyone should go to university?",
            "How can we improve the education system?"
        ],
        "Technology": [
            "How will technology change our lives in the future?",
            "What are the disadvantages of technology?",
            "Should we limit children's use of technology?",
            "How has technology affected communication?"
        ],
        "Society": [
            "How has society changed in recent years?",
            "What are the biggest challenges facing society today?",
            "How can individuals make a positive impact on society?",
            "What role does government play in social change?"
        ]
    ]
}

struct TopicCard: Codable, Identifiable {
    var id = UUID()
    let title: String
    let bulletPoints: [String]
}