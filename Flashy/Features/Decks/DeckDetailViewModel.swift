//
//  DeckDetailViewModel.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import Combine
import Foundation

@MainActor
final class DeckDetailViewModel: ObservableObject {
    @Published var deck: Deck
    @Published var errorMessage: String?

    private let service: FlashcardServiceProtocol

    init(deck: Deck, service: FlashcardServiceProtocol = MockFlashcardService()) {
        self.deck = deck
        self.service = service
    }

    func deleteCard(_ card: AnyFlashcard) async {
        do {
            try await service.deleteCard(id: card.id, fromDeck: deck.id)
            deck.cards.removeAll { $0.id == card.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshDeck() async {
        if let updated = try? await service.fetchDeck(id: deck.id) {
            deck = updated
        }
    }
}
