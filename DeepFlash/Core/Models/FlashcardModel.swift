//
//  FlashcardModel.swift
//  DeepFlash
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
    /// The primary answer to display for this card
    var displayAnswer: String { get }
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
enum DifficultyLevel: String, Codable, CaseIterable, Hashable, ColoredEnumDisplayable {
    case easy
    case medium
    case hard

    var displayName: String {
        rawValue.capitalized
    }

    var iconName: String {
        switch self {
        case .easy: return "gauge.with.dots.needle.0percent"
        case .medium: return "gauge.with.dots.needle.50percent"
        case .hard: return "gauge.with.dots.needle.100percent"
        }
    }

    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}
