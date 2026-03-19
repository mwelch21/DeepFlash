//
//  FlashcardServiceProtocol.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

protocol FlashcardServiceProtocol {
    func fetchDecks() async throws -> [Deck]
    func fetchDeck(id: UUID) async throws -> Deck?
    func saveDeck(_ deck: Deck) async throws
    func addCard(_ card: AnyFlashcard, toDeck deckID: UUID) async throws
    func deleteCard(id: UUID, fromDeck deckID: UUID) async throws
    func deleteDeck(id: UUID) async throws
}
