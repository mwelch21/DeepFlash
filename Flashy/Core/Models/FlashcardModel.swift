//
//  FlashcardModel.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation
import SwiftUI

/// Core protocol that all flashcard types must conform to
protocol FlashcardModel: Identifiable, Codable, Hashable {
    var id: UUID { get }
    var cardType: FlashcardType { get }
    var metadata: CardMetadata { get set }
}

/// Metadata attached to every flashcard
struct CardMetadata: Codable, Hashable {
    var tags: [String]
    var createdAt: Date
    var difficulty: DifficultyLevel

    static func new(tags: [String] = [], difficulty: DifficultyLevel = .medium) -> CardMetadata {
        CardMetadata(tags: tags, createdAt: Date(), difficulty: difficulty)
    }
}

/// Difficulty levels for spaced repetition
enum DifficultyLevel: String, Codable, CaseIterable, Hashable {
    case easy
    case medium
    case hard

    var displayName: String {
        rawValue.capitalized
    }

    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}
