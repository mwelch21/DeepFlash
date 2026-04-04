//
//  AppError.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

enum AppError: LocalizedError {
    case deckNotFound
    case cardNotFound
    case saveFailed
    case networkFailure
    case invalidInput(String)

    var errorDescription: String? {
        switch self {
        case .deckNotFound:
            return "Deck not found"
        case .cardNotFound:
            return "Card not found"
        case .saveFailed:
            return "Failed to save changes"
        case .networkFailure:
            return "Network connection failed"
        case .invalidInput(let message):
            return "Invalid input: \(message)"
        }
    }
}
