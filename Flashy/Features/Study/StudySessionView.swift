//
//  StudySessionView.swift
//  Flashy
//
//  Created by Claude on 3/16/26.
//

import SwiftUI

/// Represents a single study item (either a card or a drill layer)
enum StudyItem: Identifiable {
    case card(AnyFlashcard)
    case drillLayer(parent: LayeredDrillCard, layer: DrillLayer, index: Int, total: Int)

    var id: UUID {
        switch self {
        case .card(let card):
            return card.id
        case .drillLayer(_, let layer, _, _):
            return layer.id
        }
    }
}

/// Manages a study session through all cards in a deck
struct StudySessionView: View {
    let deck: Deck
    @State private var currentIndex: Int = 0
    @State private var sessionComplete: Bool = false
    @Environment(\.dismiss) private var dismiss

    /// Flattens the deck cards, expanding LayeredDrillCards into root + individual drill layers
    var studyItems: [StudyItem] {
        var items: [StudyItem] = []
        for card in deck.cards {
            items.append(.card(card))
            // Add drill layers (including nested sublayers) as separate items after their parent
            if let drill = card.layeredDrill {
                let flatLayers = flattenLayers(drill.layers)
                for (index, layer) in flatLayers.enumerated() {
                    items.append(.drillLayer(
                        parent: drill,
                        layer: layer,
                        index: index + 1,
                        total: flatLayers.count
                    ))
                }
            }
        }
        return items
    }

    /// Recursively flattens nested drill layers into a single array (depth-first)
    private func flattenLayers(_ layers: [DrillLayer]) -> [DrillLayer] {
        var result: [DrillLayer] = []
        for layer in layers {
            result.append(layer)
            result.append(contentsOf: flattenLayers(layer.subLayers))
        }
        return result
    }

    var currentItem: StudyItem? {
        guard currentIndex < studyItems.count else { return nil }
        return studyItems[currentIndex]
    }

    var body: some View {
        Group {
            if sessionComplete {
                sessionCompleteView
            } else if let item = currentItem {
                studyItemView(item)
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

    @ViewBuilder
    private func studyItemView(_ item: StudyItem) -> some View {
        switch item {
        case .card(let card):
            CardDetailView(
                card: card,
                cardNumber: currentIndex + 1,
                totalCards: studyItems.count,
                onComplete: advanceToNext
            )
            .id(card.id)

        case .drillLayer(let parent, let layer, let drillIndex, let drillTotal):
            CardDetailView(
                drillLayer: layer,
                parentQuestion: parent.rootQuestion,
                parentAnswer: parent.rootAnswer,
                drillIndex: drillIndex,
                drillTotal: drillTotal,
                cardNumber: currentIndex + 1,
                totalCards: studyItems.count,
                onComplete: advanceToNext
            )
            .id(layer.id)
        }
    }

    private var sessionCompleteView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            Text("Session Complete!")
                .font(.largeTitle.bold())

            Text("You studied \(studyItems.count) items in \(deck.name)")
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

    private func advanceToNext() {
        withAnimation(.spring(response: 0.3)) {
            if currentIndex < studyItems.count - 1 {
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
