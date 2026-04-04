//
//  BasicQACard.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

/// Simple question and answer flashcard - no drill-down
struct BasicQACard: FlashcardModel, Hashable {
    let id: UUID
    var cardType: FlashcardType { .basicQA }
    var metadata: CardMetadata
    var question: String
    var answer: String
    var answerType: AnswerType
    var displayAnswer: String { answer }

    init(
        id: UUID = UUID(),
        question: String,
        answer: String,
        answerType: AnswerType = .text,
        metadata: CardMetadata = .new()
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.answerType = answerType
        self.metadata = metadata
    }
}
