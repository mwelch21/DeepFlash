//
//  AddCardViewModel.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import Combine
import Foundation

@MainActor
final class AddCardViewModel: ObservableObject {
    // Form state
    @Published var selectedCardType: FlashcardType = .basicQA
    @Published var difficulty: DifficultyLevel = .medium
    @Published var tags: String = ""

    // BasicQA fields
    @Published var question: String = ""
    @Published var answer: String = ""

    // LayeredDrill fields
    @Published var rootQuestion: String = ""
    @Published var rootAnswer: String = ""
    @Published var layers: [DrillLayerInput] = []

    // State
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var didSaveSuccessfully = false

    private let deckID: UUID
    private let service: FlashcardServiceProtocol

    init(deckID: UUID, service: FlashcardServiceProtocol = MockFlashcardService()) {
        self.deckID = deckID
        self.service = service
    }

    var isFormValid: Bool {
        switch selectedCardType {
        case .basicQA:
            return !question.trimmingCharacters(in: .whitespaces).isEmpty &&
                   !answer.trimmingCharacters(in: .whitespaces).isEmpty
        case .layeredDrill:
            return !rootQuestion.trimmingCharacters(in: .whitespaces).isEmpty &&
                   !rootAnswer.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }

    func addLayer() {
        layers.append(DrillLayerInput())
    }

    func removeLayer(at index: Int) {
        guard layers.indices.contains(index) else { return }
        layers.remove(at: index)
    }

    func saveCard() async {
        guard isFormValid else {
            errorMessage = "Please fill in all required fields"
            return
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let parsedTags = tags.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespaces)) }
        let metadata = CardMetadata(tags: parsedTags, createdAt: Date(), difficulty: difficulty)

        let card: AnyFlashcard
        switch selectedCardType {
        case .basicQA:
            card = AnyFlashcard(BasicQACard(
                question: question.trimmingCharacters(in: .whitespaces),
                answer: answer.trimmingCharacters(in: .whitespaces),
                metadata: metadata
            ))
        case .layeredDrill:
            let drillLayers = layers.map { input in
                DrillLayer(question: input.question, answer: input.answer)
            }
            card = AnyFlashcard(LayeredDrillCard(
                rootQuestion: rootQuestion.trimmingCharacters(in: .whitespaces),
                rootAnswer: rootAnswer.trimmingCharacters(in: .whitespaces),
                layers: drillLayers,
                metadata: metadata
            ))
        }

        do {
            try await service.addCard(card, toDeck: deckID)
            didSaveSuccessfully = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func reset() {
        question = ""
        answer = ""
        rootQuestion = ""
        rootAnswer = ""
        layers = []
        tags = ""
        difficulty = .medium
        didSaveSuccessfully = false
        errorMessage = nil
    }

    /// Clears any displayed error message
    func clearError() {
        errorMessage = nil
    }
}

/// Mutable input model for drill layers in the form
struct DrillLayerInput: Identifiable {
    let id = UUID()
    var question: String = ""
    var answer: String = ""
}
