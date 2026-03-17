//
//  StudySessionView.swift
//  Flashy
//
//  Created by Claude on 3/16/26.
//

import SwiftUI

/// Manages a study session through all cards in a deck
struct StudySessionView: View {
    let deck: Deck
    @State private var currentIndex: Int = 0
    @State private var sessionComplete: Bool = false
    @Environment(\.dismiss) private var dismiss

    var currentCard: AnyFlashcard? {
        guard currentIndex < deck.cards.count else { return nil }
        return deck.cards[currentIndex]
    }

    var body: some View {
        Group {
            if sessionComplete {
                sessionCompleteView
            } else if let card = currentCard {
                CardDetailView(
                    card: card,
                    cardNumber: currentIndex + 1,
                    totalCards: deck.cards.count,
                    onComplete: advanceToNextCard
                )
            } else {
                // Empty deck
                ContentUnavailableView(
                    "No Cards",
                    systemImage: "rectangle.on.rectangle.slash",
                    description: Text("This deck has no cards to study")
                )
            }
        }
        .navigationBarBackButtonHidden(sessionComplete)
    }

    private var sessionCompleteView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            Text("Session Complete!")
                .font(.largeTitle.bold())

            Text("You studied \(deck.cards.count) cards in \(deck.name)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)

            Button {
                // Restart session
                withAnimation {
                    currentIndex = 0
                    sessionComplete = false
                }
            } label: {
                Text("Study Again")
                    .font(.headline)
                    .foregroundStyle(.blue)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .navigationTitle("Complete")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func advanceToNextCard() {
        withAnimation(.spring(response: 0.3)) {
            if currentIndex < deck.cards.count - 1 {
                currentIndex += 1
            } else {
                sessionComplete = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        StudySessionView(deck: Deck.mock())
    }
}
