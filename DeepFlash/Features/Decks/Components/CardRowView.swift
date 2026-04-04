//
//  CardRowView.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct CardRowView: View {
    let card: AnyFlashcard

    var body: some View {
        HStack(spacing: 12) {
            // Type indicator
            Image(systemName: card.cardType.iconName)
                .font(.body)
                .foregroundStyle(card.metadata.difficulty.color)
                .frame(width: 28, height: 28)
                .background(card.metadata.difficulty.color.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(card.question)
                    .font(.body)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(card.cardType.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let drill = card.layeredDrill {
                        Text("Depth: \(drill.depth)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(card.metadata.difficulty.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(card.metadata.difficulty.color.opacity(0.2))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        CardRowView(card: AnyFlashcard(BasicQACard.mock()))
        CardRowView(card: AnyFlashcard(LayeredDrillCard.mock()))
    }
}
