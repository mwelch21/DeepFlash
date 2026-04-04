//
//  Model+Mock.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

extension BasicQACard {
    static func mock(
        question: String = "Sample question?",
        answer: String = "Sample answer",
        difficulty: DifficultyLevel = .medium
    ) -> BasicQACard {
        BasicQACard(
            question: question,
            answer: answer,
            metadata: CardMetadata(tags: ["mock"], createdAt: Date(), difficulty: difficulty)
        )
    }
}

extension LayeredDrillCard {
    static func mock() -> LayeredDrillCard {
        LayeredDrillCard(
            rootQuestion: "What is the main concept?",
            rootAnswer: "This is the main answer",
            layers: [
                DrillLayer(question: "What is sub-question 1?", answer: "Sub-answer 1"),
                DrillLayer(question: "What is sub-question 2?", answer: "Sub-answer 2")
            ],
            metadata: CardMetadata(tags: ["mock"], createdAt: Date(), difficulty: .hard)
        )
    }
}

extension Deck {
    static func mock() -> Deck {
        Deck(
            name: "Mock Deck",
            description: "A deck for testing",
            iconName: "star",
            color: .purple,
            cards: [
                AnyFlashcard(BasicQACard.mock()),
                AnyFlashcard(LayeredDrillCard.mock())
            ]
        )
    }
}
