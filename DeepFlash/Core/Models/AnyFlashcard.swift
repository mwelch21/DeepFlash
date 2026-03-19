//
//  AnyFlashcard.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

/// Type-erased wrapper to store heterogeneous flashcard types in arrays
/// Uses enum for type-safe pattern matching and memory efficiency
enum AnyFlashcard: Identifiable, Codable, Hashable {
    case basicQA(BasicQACard)
    case layeredDrill(LayeredDrillCard)

    // MARK: - Identifiable

    var id: UUID {
        switch self {
        case .basicQA(let card): return card.id
        case .layeredDrill(let card): return card.id
        }
    }

    // MARK: - Card Type

    var cardType: FlashcardType {
        switch self {
        case .basicQA: return .basicQA
        case .layeredDrill: return .layeredDrill
        }
    }

    // MARK: - Convenience Accessors

    /// Returns the BasicQACard if this is a basicQA type, nil otherwise
    var basicQA: BasicQACard? {
        if case .basicQA(let card) = self { return card }
        return nil
    }

    /// Returns the LayeredDrillCard if this is a layeredDrill type, nil otherwise
    var layeredDrill: LayeredDrillCard? {
        if case .layeredDrill(let card) = self { return card }
        return nil
    }

    // MARK: - Common Properties

    var question: String {
        switch self {
        case .basicQA(let card): return card.question
        case .layeredDrill(let card): return card.rootQuestion
        }
    }

    var metadata: CardMetadata {
        switch self {
        case .basicQA(let card): return card.metadata
        case .layeredDrill(let card): return card.metadata
        }
    }

    var answerType: AnswerType {
        switch self {
        case .basicQA(let card): return card.answerType
        case .layeredDrill(let card): return card.answerType
        }
    }

    var displayAnswer: String {
        switch self {
        case .basicQA(let card): return card.displayAnswer
        case .layeredDrill(let card): return card.displayAnswer
        }
    }

    // MARK: - Convenience Initializers

    init(_ card: BasicQACard) {
        self = .basicQA(card)
    }

    init(_ card: LayeredDrillCard) {
        self = .layeredDrill(card)
    }
}
