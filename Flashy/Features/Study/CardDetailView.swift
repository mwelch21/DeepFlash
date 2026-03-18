//
//  CardDetailView.swift
//  Flashy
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
        cardSection(
            title: "Question",
            content: card.question,
            icon: "questionmark.circle.fill",
            color: .blue
        )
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
            Button {
                withAnimation(.spring(response: 0.3)) {
                    studyMode = .revealed
                }
            } label: {
                Label("Show", systemImage: "eye.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Button {
                withAnimation(.spring(response: 0.3)) {
                    studyMode = .trying
                }
            } label: {
                Label("Try", systemImage: "pencil")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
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
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        studyMode = .revealed
                    }
                } label: {
                    Label("Show Answer", systemImage: "eye.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    withAnimation(.spring(response: 0.3)) {
                        studyMode = .revealed
                    }
                } label: {
                    Label("Submit", systemImage: "arrow.right.circle.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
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
        VStack(alignment: .leading, spacing: 8) {
            Label("Your Answer", systemImage: "person.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.orange)

            if card.answerType == .code {
                Text(userGuess)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(white: 0.12))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Text(userGuess)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var answerCard: some View {
        Group {
            if card.answerType == .code {
                codeAnswerSection
            } else {
                cardSection(
                    title: "Answer",
                    content: currentAnswer,
                    icon: "checkmark.circle.fill",
                    color: .green
                )
            }
        }
    }

    private var codeAnswerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Answer", systemImage: "checkmark.circle.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.green)

            Text(currentAnswer)
                .font(.system(.body, design: .monospaced))
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(white: 0.12))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var currentAnswer: String {
        if let basicQA = card.basicQA {
            return basicQA.answer
        } else if let layeredDrill = card.layeredDrill {
            return layeredDrill.rootAnswer
        }
        return ""
    }

    // MARK: - Rating Section

    private var ratingSection: some View {
        VStack(spacing: 12) {
            Text("How did you do?")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(StudyRating.allCases, id: \.self) { rating in
                    ratingButton(rating)
                }

                // Skip button (same size as rating buttons)
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        handleRatingOrSkip(nil)
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "forward.fill")
                            .font(.title3)
                        Text("Skip")
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray5))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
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

    private func ratingButton(_ rating: StudyRating) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                handleRatingOrSkip(rating)
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: rating.iconName)
                    .font(.title3)
                Text(rating.displayName)
                    .font(.caption)
            }
            .foregroundStyle(selectedRating == rating ? .white : rating.color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(selectedRating == rating ? rating.color : rating.color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Helper Views

    private func cardSection(title: String, content: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(color)

            Text(content)
                .font(.title3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Details", systemImage: "info.circle")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Label(card.cardType.displayName, systemImage: card.cardType.iconName)
                    .font(.caption)

                Label(card.metadata.difficulty.displayName, systemImage: "gauge.medium")
                    .font(.caption)

                if !card.metadata.tags.isEmpty {
                    Label(card.metadata.tags.joined(separator: ", "), systemImage: "tag")
                        .font(.caption)
                }
            }
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
