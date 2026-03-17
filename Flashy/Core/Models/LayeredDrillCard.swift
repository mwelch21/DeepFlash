//
//  LayeredDrillCard.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

/// A flashcard with multiple drill-down layers
/// Each layer is a sub-question that digs deeper into the topic
struct LayeredDrillCard: FlashcardModel, Hashable {
    let id: UUID
    var cardType: FlashcardType { .layeredDrill }
    var metadata: CardMetadata
    var rootQuestion: String
    var rootAnswer: String
    var layers: [DrillLayer]

    init(
        id: UUID = UUID(),
        rootQuestion: String,
        rootAnswer: String,
        layers: [DrillLayer] = [],
        metadata: CardMetadata = .new()
    ) {
        self.id = id
        self.rootQuestion = rootQuestion
        self.rootAnswer = rootAnswer
        self.layers = layers
        self.metadata = metadata
    }

    /// Total depth including root (1 = just root, 2+ = has sub-questions)
    var depth: Int {
        layers.isEmpty ? 1 : 1 + maxLayerDepth(layers)
    }

    private func maxLayerDepth(_ layers: [DrillLayer]) -> Int {
        guard !layers.isEmpty else { return 0 }
        return 1 + (layers.map { maxLayerDepth($0.subLayers) }.max() ?? 0)
    }
}

/// A single drill-down layer with its own sub-questions
struct DrillLayer: Codable, Hashable, Identifiable {
    let id: UUID
    var question: String
    var answer: String
    var subLayers: [DrillLayer]

    init(
        id: UUID = UUID(),
        question: String,
        answer: String,
        subLayers: [DrillLayer] = []
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.subLayers = subLayers
    }
}
