//
//  AnswerType.swift
//  DeepFlash
//
//  Created by Claude on 3/15/26.
//

import Foundation

/// The type of answer input expected for a flashcard
/// Used to determine the appropriate input UI during study
enum AnswerType: String, Codable, CaseIterable, Hashable, EnumDisplayable {
    case text
    case code
    // Future: case multipleChoice, case drawing

    var displayName: String {
        switch self {
        case .text: return "Text"
        case .code: return "Code"
        }
    }

    var iconName: String {
        switch self {
        case .text: return "text.alignleft"
        case .code: return "chevron.left.forwardslash.chevron.right"
        }
    }

    var placeholder: String {
        switch self {
        case .text: return "Type your answer..."
        case .code: return "Write your code..."
        }
    }
}

/// Supported programming languages for code answers
enum CodeLanguage: String, Codable, CaseIterable, Hashable, EnumDisplayable {
    case python
    case swift

    var displayName: String {
        switch self {
        case .python: return "Python"
        case .swift: return "Swift"
        }
    }

    var iconName: String {
        switch self {
        case .python: return "chevron.left.forwardslash.chevron.right"
        case .swift: return "swift"
        }
    }
}
