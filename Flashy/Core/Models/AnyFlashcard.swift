//
//  AnyFlashcard.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

/// Type-erased wrapper to store heterogeneous flashcard types in arrays
struct AnyFlashcard: Identifiable, Codable, Hashable {
    let id: UUID
    let cardType: FlashcardType

    private let _basicQA: BasicQACard?
    private let _layeredDrill: LayeredDrillCard?

    var basicQA: BasicQACard? { _basicQA }
    var layeredDrill: LayeredDrillCard? { _layeredDrill }

    var question: String {
        switch cardType {
        case .basicQA: return _basicQA?.question ?? ""
        case .layeredDrill: return _layeredDrill?.rootQuestion ?? ""
        }
    }

    var metadata: CardMetadata {
        switch cardType {
        case .basicQA: return _basicQA?.metadata ?? .new()
        case .layeredDrill: return _layeredDrill?.metadata ?? .new()
        }
    }

    var answerType: AnswerType {
        switch cardType {
        case .basicQA: return _basicQA?.answerType ?? .text
        case .layeredDrill: return _layeredDrill?.answerType ?? .text
        }
    }

    init(_ card: BasicQACard) {
        self.id = card.id
        self.cardType = .basicQA
        self._basicQA = card
        self._layeredDrill = nil
    }

    init(_ card: LayeredDrillCard) {
        self.id = card.id
        self.cardType = .layeredDrill
        self._basicQA = nil
        self._layeredDrill = card
    }
}
