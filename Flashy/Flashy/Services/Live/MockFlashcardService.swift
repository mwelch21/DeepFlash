//
//  MockFlashcardService.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import Foundation

final class MockFlashcardService: FlashcardServiceProtocol {

    // In-memory storage
    private var decks: [Deck]

    init() {
        self.decks = Self.createMockData()
    }

    func fetchDecks() async throws -> [Deck] {
        // Simulate network delay for realistic behavior
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3s
        return decks
    }

    func fetchDeck(id: UUID) async throws -> Deck? {
        decks.first { $0.id == id }
    }

    func saveDeck(_ deck: Deck) async throws {
        if let index = decks.firstIndex(where: { $0.id == deck.id }) {
            decks[index] = deck
        } else {
            decks.append(deck)
        }
    }

    func addCard(_ card: AnyFlashcard, toDeck deckID: UUID) async throws {
        guard let index = decks.firstIndex(where: { $0.id == deckID }) else {
            throw AppError.deckNotFound
        }
        decks[index].cards.append(card)
    }

    func deleteCard(id: UUID, fromDeck deckID: UUID) async throws {
        guard let deckIndex = decks.firstIndex(where: { $0.id == deckID }) else {
            throw AppError.deckNotFound
        }
        decks[deckIndex].cards.removeAll { $0.id == id }
    }

    func deleteDeck(id: UUID) async throws {
        decks.removeAll { $0.id == id }
    }

    // MARK: - Mock Data Creation

    private static func createMockData() -> [Deck] {
        [
            createSpanishVocabularyDeck(),
            createBiologyDeck(),
            createMathDeck()
        ]
    }

    /// Spanish Vocabulary - shallow BasicQA cards only
    private static func createSpanishVocabularyDeck() -> Deck {
        let cards: [AnyFlashcard] = [
            AnyFlashcard(BasicQACard(
                question: "How do you say 'Hello' in Spanish?",
                answer: "Hola",
                metadata: CardMetadata(tags: ["greetings"], createdAt: Date(), difficulty: .easy)
            )),
            AnyFlashcard(BasicQACard(
                question: "What is 'Goodbye' in Spanish?",
                answer: "Adiós",
                metadata: CardMetadata(tags: ["greetings"], createdAt: Date(), difficulty: .easy)
            )),
            AnyFlashcard(BasicQACard(
                question: "Translate 'Thank you' to Spanish",
                answer: "Gracias",
                metadata: CardMetadata(tags: ["common phrases"], createdAt: Date(), difficulty: .easy)
            )),
            AnyFlashcard(BasicQACard(
                question: "What does 'Por favor' mean?",
                answer: "Please",
                metadata: CardMetadata(tags: ["common phrases"], createdAt: Date(), difficulty: .easy)
            )),
            AnyFlashcard(BasicQACard(
                question: "How do you say 'I don't understand' in Spanish?",
                answer: "No entiendo",
                metadata: CardMetadata(tags: ["common phrases"], createdAt: Date(), difficulty: .medium)
            ))
        ]

        return Deck(
            name: "Spanish Vocabulary",
            description: "Essential Spanish words and phrases for beginners",
            iconName: "globe.americas",
            color: .orange,
            cards: cards
        )
    }

    /// Biology - deep LayeredDrill cards with multiple drill-down layers
    private static func createBiologyDeck() -> Deck {
        let cards: [AnyFlashcard] = [
            // Deep 3-layer card: Photosynthesis
            AnyFlashcard(LayeredDrillCard(
                rootQuestion: "What is photosynthesis?",
                rootAnswer: "The process by which plants convert light energy into chemical energy (glucose)",
                layers: [
                    DrillLayer(
                        question: "What are the inputs of photosynthesis?",
                        answer: "Carbon dioxide (CO2), water (H2O), and light energy",
                        subLayers: [
                            DrillLayer(
                                question: "Where does the CO2 enter the plant?",
                                answer: "Through stomata (small pores) on the underside of leaves"
                            ),
                            DrillLayer(
                                question: "What provides the light energy?",
                                answer: "Sunlight, absorbed by chlorophyll in chloroplasts"
                            )
                        ]
                    ),
                    DrillLayer(
                        question: "What are the outputs of photosynthesis?",
                        answer: "Glucose (C6H12O6) and oxygen (O2)",
                        subLayers: [
                            DrillLayer(
                                question: "What happens to the glucose produced?",
                                answer: "Used for energy (cellular respiration) or stored as starch"
                            ),
                            DrillLayer(
                                question: "Where does the oxygen go?",
                                answer: "Released into the atmosphere through stomata"
                            )
                        ]
                    )
                ],
                metadata: CardMetadata(tags: ["plants", "energy"], createdAt: Date(), difficulty: .hard)
            )),

            // Deep 2-layer card: Cell Structure
            AnyFlashcard(LayeredDrillCard(
                rootQuestion: "What are the main parts of a cell?",
                rootAnswer: "Nucleus, cytoplasm, cell membrane, and organelles",
                layers: [
                    DrillLayer(
                        question: "What is the function of the nucleus?",
                        answer: "Contains DNA and controls cell activities"
                    ),
                    DrillLayer(
                        question: "What is the role of mitochondria?",
                        answer: "Powerhouse of the cell - produces ATP through cellular respiration"
                    ),
                    DrillLayer(
                        question: "What does the cell membrane do?",
                        answer: "Controls what enters and leaves the cell (selective permeability)"
                    )
                ],
                metadata: CardMetadata(tags: ["cells"], createdAt: Date(), difficulty: .medium)
            )),

            // Shallow BasicQA card in Biology
            AnyFlashcard(BasicQACard(
                question: "What is DNA?",
                answer: "Deoxyribonucleic acid - the molecule that carries genetic instructions",
                metadata: CardMetadata(tags: ["genetics"], createdAt: Date(), difficulty: .medium)
            )),

            // Another deep card: Mitosis
            AnyFlashcard(LayeredDrillCard(
                rootQuestion: "What is mitosis?",
                rootAnswer: "Cell division resulting in two identical daughter cells",
                layers: [
                    DrillLayer(
                        question: "What are the phases of mitosis?",
                        answer: "Prophase, Metaphase, Anaphase, Telophase (PMAT)",
                        subLayers: [
                            DrillLayer(
                                question: "What happens in Prophase?",
                                answer: "Chromosomes condense, nuclear envelope breaks down"
                            ),
                            DrillLayer(
                                question: "What happens in Metaphase?",
                                answer: "Chromosomes line up at the cell's equator"
                            ),
                            DrillLayer(
                                question: "What happens in Anaphase?",
                                answer: "Sister chromatids separate and move to opposite poles"
                            ),
                            DrillLayer(
                                question: "What happens in Telophase?",
                                answer: "Nuclear envelopes reform, chromosomes decondense"
                            )
                        ]
                    )
                ],
                metadata: CardMetadata(tags: ["cells", "division"], createdAt: Date(), difficulty: .hard)
            ))
        ]

        return Deck(
            name: "Biology",
            description: "Cell biology and plant processes with drill-down questions",
            iconName: "leaf",
            color: .green,
            cards: cards
        )
    }

    /// Math - mix of shallow and medium depth
    private static func createMathDeck() -> Deck {
        let cards: [AnyFlashcard] = [
            AnyFlashcard(BasicQACard(
                question: "What is the Pythagorean theorem?",
                answer: "a² + b² = c² (for right triangles)",
                metadata: CardMetadata(tags: ["geometry"], createdAt: Date(), difficulty: .easy)
            )),
            AnyFlashcard(BasicQACard(
                question: "What is the quadratic formula?",
                answer: "x = (-b ± √(b²-4ac)) / 2a",
                metadata: CardMetadata(tags: ["algebra"], createdAt: Date(), difficulty: .medium)
            )),
            AnyFlashcard(LayeredDrillCard(
                rootQuestion: "What is a derivative?",
                rootAnswer: "The instantaneous rate of change of a function",
                layers: [
                    DrillLayer(
                        question: "What is the derivative of x²?",
                        answer: "2x (using power rule)"
                    ),
                    DrillLayer(
                        question: "What is the derivative of sin(x)?",
                        answer: "cos(x)"
                    )
                ],
                metadata: CardMetadata(tags: ["calculus"], createdAt: Date(), difficulty: .hard)
            ))
        ]

        return Deck(
            name: "Mathematics",
            description: "Formulas and concepts from algebra to calculus",
            iconName: "function",
            color: .blue,
            cards: cards
        )
    }
}
