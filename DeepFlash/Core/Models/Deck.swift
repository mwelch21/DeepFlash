//
//  Deck.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation
import SwiftUI

/// A collection of flashcards grouped by topic
struct Deck: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var description: String
    var iconName: String
    var color: DeckColor
    var cards: [AnyFlashcard]
    var createdAt: Date
    var lastStudiedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        description: String = "",
        iconName: String = "rectangle.stack",
        color: DeckColor = .blue,
        cards: [AnyFlashcard] = [],
        createdAt: Date = Date(),
        lastStudiedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.iconName = iconName
        self.color = color
        self.cards = cards
        self.createdAt = createdAt
        self.lastStudiedAt = lastStudiedAt
    }

    var cardCount: Int { cards.count }

    var basicQACount: Int {
        cards.filter { $0.cardType == .basicQA }.count
    }

    var layeredDrillCount: Int {
        cards.filter { $0.cardType == .layeredDrill }.count
    }
}

/// Deck color options for visual distinction
enum DeckColor: String, Codable, CaseIterable, Hashable {
    case blue, green, orange, purple, red, teal

    var swiftUIColor: Color {
        switch self {
        case .blue: return .blue
        case .green: return .green
        case .orange: return .orange
        case .purple: return .purple
        case .red: return .red
        case .teal: return .teal
        }
    }
}
