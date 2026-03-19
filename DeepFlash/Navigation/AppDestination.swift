//
//  AppDestination.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

/// All possible navigation destinations in the app
enum AppDestination: Hashable {
    case deckDetail(Deck)
    case addCard(deckID: UUID)
    case cardDetail(AnyFlashcard)
    case studySession(Deck)
}
