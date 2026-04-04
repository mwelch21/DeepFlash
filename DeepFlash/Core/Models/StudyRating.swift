//
//  StudyRating.swift
//  DeepFlash
//
//  Created by Claude on 3/15/26.
//

import SwiftUI

/// User's self-assessment rating after viewing a flashcard answer
/// Separate from DifficultyLevel which represents the card's inherent difficulty
enum StudyRating: String, Codable, CaseIterable, Hashable, ColoredEnumDisplayable {
    case easy    // Got it easily
    case medium  // Got it with some effort
    case hard    // Struggled or didn't get it

    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }

    var description: String {
        switch self {
        case .easy: return "Got it!"
        case .medium: return "With effort"
        case .hard: return "Struggled"
        }
    }

    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }

    var iconName: String {
        switch self {
        case .easy: return "checkmark.circle.fill"
        case .medium: return "minus.circle.fill"
        case .hard: return "xmark.circle.fill"
        }
    }
}
