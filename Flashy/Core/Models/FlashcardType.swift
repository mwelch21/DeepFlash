//
//  FlashcardType.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

/// All supported flashcard types - add new cases here when extending
enum FlashcardType: String, Codable, CaseIterable, Hashable {
    case basicQA
    case layeredDrill
    // Future: case imageCard, case videoCard

    var displayName: String {
        switch self {
        case .basicQA: return "Basic Q&A"
        case .layeredDrill: return "Layered Drill"
        }
    }

    var iconName: String {
        switch self {
        case .basicQA: return "rectangle.on.rectangle"
        case .layeredDrill: return "square.stack.3d.down.right"
        }
    }
}
