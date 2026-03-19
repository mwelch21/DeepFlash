//
//  DeckListViewModel.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Combine
import Foundation

@MainActor
final class DeckListViewModel: ObservableObject {
    @Published var decks: [Deck] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service: FlashcardServiceProtocol

    init(service: FlashcardServiceProtocol = MockFlashcardService()) {
        self.service = service
    }

    func loadDecks() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            decks = try await service.fetchDecks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteDeck(_ deck: Deck) async {
        do {
            try await service.deleteDeck(id: deck.id)
            decks.removeAll { $0.id == deck.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Clears any displayed error message
    func clearError() {
        errorMessage = nil
    }
}
