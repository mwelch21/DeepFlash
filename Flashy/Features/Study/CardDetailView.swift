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

    // Root card state
    @State private var studyMode: StudyMode = .initial
    @State private var userGuess: String = ""
    @State private var selectedRating: StudyRating? = nil

    // Drill layer state
    @State private var layerModes: [UUID: StudyMode] = [:]
    @State private var layerGuesses: [UUID: String] = [:]
    @State private var expandedLayers: Set<UUID> = []

    // For standalone usage (previews, single card view)
    init(card: AnyFlashcard, cardNumber: Int = 1, totalCards: Int = 1, onComplete: @escaping () -> Void = {}) {
        self.card = card
        self.cardNumber = cardNumber
        self.totalCards = totalCards
        self.onComplete = onComplete
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Question Card
                questionSection

                // Answer interaction area
                answerInteractionSection

                // Rating section (after reveal)
                if studyMode == .revealed {
                    ratingSection
                }

                // Metadata (always visible)
                metadataSection
            }
            .padding()
        }
        .navigationTitle("Card \(cardNumber) of \(totalCards)")
        .navigationBarTitleDisplayMode(.inline)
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
            TextField("Type your answer...", text: $userGuess, axis: .vertical)
                .textFieldStyle(.plain)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .lineLimit(3...6)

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

            // Show drill layers for LayeredDrill cards
            if let layeredDrill = card.layeredDrill, !layeredDrill.layers.isEmpty {
                drillLayersSection(layers: layeredDrill.layers)
            }
        }
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
    }

    private var userGuessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Your Answer", systemImage: "person.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.orange)

            Text(userGuess)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var answerCard: some View {
        cardSection(
            title: "Answer",
            content: currentAnswer,
            icon: "checkmark.circle.fill",
            color: .green
        )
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
        // Brief visual feedback, then advance
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onComplete()
        }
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

    // MARK: - Drill Layers Section

    private func drillLayersSection(layers: [DrillLayer]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Drill Down", systemImage: "square.stack.3d.down.right.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.purple)

            ForEach(layers) { layer in
                DrillLayerRowView(
                    layer: layer,
                    layerModes: $layerModes,
                    layerGuesses: $layerGuesses,
                    expandedLayers: $expandedLayers
                )
            }
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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

// MARK: - Drill Layer Row View

/// Separate struct to handle recursive drill layer rendering with Try/Show support
struct DrillLayerRowView: View {
    let layer: DrillLayer
    @Binding var layerModes: [UUID: StudyMode]
    @Binding var layerGuesses: [UUID: String]
    @Binding var expandedLayers: Set<UUID>

    private var mode: StudyMode {
        layerModes[layer.id] ?? .initial
    }

    private var guess: String {
        layerGuesses[layer.id] ?? ""
    }

    private var isExpanded: Bool {
        expandedLayers.contains(layer.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Question row (tap to expand)
            questionRow

            // Expanded content
            if isExpanded {
                expandedContent
            }
        }
        .padding(.vertical, 4)
    }

    private var questionRow: some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                if isExpanded {
                    expandedLayers.remove(layer.id)
                } else {
                    expandedLayers.insert(layer.id)
                }
            }
        } label: {
            HStack {
                Image(systemName: isExpanded ? "chevron.down.circle.fill" : "chevron.right.circle.fill")
                    .foregroundStyle(.purple)

                Text(layer.question)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch mode {
            case .initial:
                layerInitialOptions

            case .trying:
                layerTryInput

            case .revealed:
                layerRevealedContent
            }

            // Nested sub-layers (recursive)
            if mode == .revealed && !layer.subLayers.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(layer.subLayers) { subLayer in
                        DrillLayerRowView(
                            layer: subLayer,
                            layerModes: $layerModes,
                            layerGuesses: $layerGuesses,
                            expandedLayers: $expandedLayers
                        )
                    }
                }
                .padding(.leading, 16)
            }
        }
        .padding(.leading, 28)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var layerInitialOptions: some View {
        HStack(spacing: 8) {
            Button {
                withAnimation(.spring(response: 0.3)) {
                    layerModes[layer.id] = .revealed
                }
            } label: {
                Label("Show", systemImage: "eye.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            Button {
                withAnimation(.spring(response: 0.3)) {
                    layerModes[layer.id] = .trying
                }
            } label: {
                Label("Try", systemImage: "pencil")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    private var layerTryInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Type your answer...", text: Binding(
                get: { layerGuesses[layer.id] ?? "" },
                set: { layerGuesses[layer.id] = $0 }
            ), axis: .vertical)
                .textFieldStyle(.plain)
                .font(.caption)
                .padding(8)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .lineLimit(2...4)

            HStack(spacing: 8) {
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        layerModes[layer.id] = .revealed
                    }
                } label: {
                    Text("Show")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.gray)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                Button {
                    withAnimation(.spring(response: 0.3)) {
                        layerModes[layer.id] = .revealed
                    }
                } label: {
                    Text("Submit")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
        }
    }

    private var layerRevealedContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Show user's guess if they tried
            if let guess = layerGuesses[layer.id], !guess.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "person.fill")
                        .font(.caption2)
                    Text(guess)
                        .font(.caption)
                }
                .foregroundStyle(.orange)
                .padding(6)
                .background(Color.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            // Show the answer
            Text(layer.answer)
                .font(.subheadline)
                .foregroundStyle(.secondary)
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
