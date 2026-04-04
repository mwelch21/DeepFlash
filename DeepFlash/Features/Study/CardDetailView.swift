//
//  CardDetailView.swift
//  DeepFlash
//
//  Created by Claude on 3/15/26.
//

import SwiftUI

/// Study mode state for the card
enum StudyMode: Equatable {
    case initial    // Show/Try options visible
    case trying     // User is typing their guess
    case revealed   // Answer is shown
}

struct CardDetailView: View {
    let card: AnyFlashcard
    let cardNumber: Int
    let totalCards: Int
    let onComplete: () -> Void

    // For drill layer context (shows parent Q&A)
    let parentContext: (question: String, answer: String)?
    let drillInfo: (index: Int, total: Int)?

    // Root card state
    @State private var studyMode: StudyMode = .initial
    @State private var userGuess: String = ""
    @State private var selectedRating: StudyRating? = nil
    @State private var selectedLanguage: CodeLanguage = .python

    // For standalone usage (previews, single card view)
    init(card: AnyFlashcard, cardNumber: Int = 1, totalCards: Int = 1, onComplete: @escaping () -> Void = {}) {
        self.card = card
        self.cardNumber = cardNumber
        self.totalCards = totalCards
        self.onComplete = onComplete
        self.parentContext = nil
        self.drillInfo = nil
    }

    // For drill layers - treat them as individual cards
    init(drillLayer: DrillLayer, parentQuestion: String, parentAnswer: String,
         drillIndex: Int, drillTotal: Int,
         cardNumber: Int, totalCards: Int, onComplete: @escaping () -> Void) {
        // Create a BasicQA-like card from the drill layer
        self.card = AnyFlashcard(BasicQACard(
            id: drillLayer.id,
            question: drillLayer.question,
            answer: drillLayer.answer,
            answerType: drillLayer.answerType,
            metadata: .new()
        ))
        self.cardNumber = cardNumber
        self.totalCards = totalCards
        self.onComplete = onComplete
        self.parentContext = (parentQuestion, parentAnswer)
        self.drillInfo = (drillIndex, drillTotal)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Parent context for drill layers
                if let context = parentContext, let drill = drillInfo {
                    parentContextSection(
                        question: context.question,
                        answer: context.answer,
                        drillIndex: drill.index,
                        drillTotal: drill.total
                    )
                }

                // Question Card
                questionSection

                // Answer interaction area
                answerInteractionSection

                // Rating section (after reveal)
                if studyMode == .revealed {
                    ratingSection
                }

                // Metadata (always visible, but not for drill layers)
                if parentContext == nil {
                    metadataSection
                }
            }
            .padding()
        }
        .navigationTitle(navigationTitleText)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var navigationTitleText: String {
        if let drill = drillInfo {
            return "Drill \(drill.index)/\(drill.total) - Card \(cardNumber) of \(totalCards)"
        }
        return "Card \(cardNumber) of \(totalCards)"
    }

    // MARK: - Parent Context Section (for drill layers)

    private func parentContextSection(question: String, answer: String, drillIndex: Int, drillTotal: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "arrow.turn.down.right")
                    .foregroundStyle(.purple)
                Text("Follow-up \(drillIndex) of \(drillTotal)")
                    .font(.caption.bold())
                    .foregroundStyle(.purple)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("From: \(question)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Text("Answer: \(answer)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.purple.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Question Section

    private var questionSection: some View {
        TitledCard(title: "Question", icon: "questionmark.circle.fill", color: .blue, text: card.question)
    }

    // MARK: - Answer Interaction

    private var answerInteractionSection: some View {
        VStack(spacing: 16) {
            switch studyMode {
            case .initial:
                initialOptionsSection

            case .trying:
                tryInputSection

            case .revealed:
                revealedSection
            }
        }
    }

    private var initialOptionsSection: some View {
        HStack(spacing: 12) {
            PrimaryButton(title: "Show", icon: "eye.fill", color: .blue) {
                withAnimation(.spring(response: 0.3)) {
                    studyMode = .revealed
                }
            }

            PrimaryButton(title: "Try", icon: "pencil", color: .orange) {
                withAnimation(.spring(response: 0.3)) {
                    studyMode = .trying
                }
            }
        }
    }

    private var tryInputSection: some View {
        VStack(spacing: 12) {
            // Input area - switch based on answer type
            switch card.answerType {
            case .text:
                TextField("Type your answer...", text: $userGuess, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .lineLimit(3...6)

            case .code:
                CodeEditorView(code: $userGuess, language: $selectedLanguage)
                    .frame(minHeight: 150)
            }

            HStack(spacing: 12) {
                PrimaryButton(title: "Show Answer", icon: "eye.fill", color: .gray, size: .small) {
                    withAnimation(.spring(response: 0.3)) {
                        studyMode = .revealed
                    }
                }

                PrimaryButton(title: "Submit", icon: "arrow.right.circle.fill", color: .green, size: .small) {
                    withAnimation(.spring(response: 0.3)) {
                        studyMode = .revealed
                    }
                }
            }
        }
    }

    private var revealedSection: some View {
        VStack(spacing: 16) {
            // Show user's guess if they tried
            if !userGuess.isEmpty {
                userGuessSection
            }

            // Show the answer
            answerCard

            // Note: Drill layers are now shown as individual cards in the study session,
            // so we don't display them inline here anymore
        }
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
    }

    private var userGuessSection: some View {
        Group {
            if card.answerType == .code {
                CodeCard(title: "Your Answer", icon: "person.fill", color: .orange, code: userGuess)
            } else {
                TitledCard(title: "Your Answer", icon: "person.fill", color: .orange, text: userGuess)
            }
        }
    }

    private var answerCard: some View {
        Group {
            if card.answerType == .code {
                CodeCard(title: "Answer", icon: "checkmark.circle.fill", color: .green, code: card.displayAnswer)
            } else {
                TitledCard(title: "Answer", icon: "checkmark.circle.fill", color: .green, text: card.displayAnswer)
            }
        }
    }

    // MARK: - Rating Section

    private var ratingSection: some View {
        VStack(spacing: 12) {
            Text("How did you do?")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(StudyRating.allCases, id: \.self) { rating in
                    RatingButton(
                        title: rating.displayName,
                        icon: rating.iconName,
                        color: rating.color,
                        isSelected: selectedRating == rating
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            handleRatingOrSkip(rating)
                        }
                    }
                }

                // Skip button (same size as rating buttons)
                RatingButton(
                    title: "Skip",
                    icon: "forward.fill",
                    color: .secondary,
                    isSelected: false
                ) {
                    withAnimation(.spring(response: 0.3)) {
                        handleRatingOrSkip(nil)
                    }
                }
            }

            if let rating = selectedRating {
                HStack {
                    Image(systemName: rating.iconName)
                    Text("Rated: \(rating.displayName)")
                }
                .font(.caption)
                .foregroundStyle(rating.color)
                .transition(.opacity)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func handleRatingOrSkip(_ rating: StudyRating?) {
        selectedRating = rating
        // Call onComplete immediately - StudySessionView handles the transition
        onComplete()
    }

    // MARK: - Helper Views

    private var metadataSection: some View {
        InfoCard(title: "Details", icon: "info.circle") {
            HStack(spacing: 16) {
                Label(card.cardType.displayName, systemImage: card.cardType.iconName)
                    .font(.caption)

                Label(card.metadata.difficulty.displayName, systemImage: card.metadata.difficulty.iconName)
                    .font(.caption)

                if !card.metadata.tags.isEmpty {
                    Label(card.metadata.tags.joined(separator: ", "), systemImage: "tag")
                        .font(.caption)
                }
            }
        }
    }
}

// MARK: - Previews

#Preview("Basic QA") {
    NavigationStack {
        CardDetailView(card: AnyFlashcard(BasicQACard.mock()))
    }
}

#Preview("Layered Drill") {
    NavigationStack {
        CardDetailView(card: AnyFlashcard(LayeredDrillCard.mock()))
    }
}
