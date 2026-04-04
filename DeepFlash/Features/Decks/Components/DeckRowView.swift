//
//  DeckRowView.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct DeckRowView: View {
    let deck: Deck

    var body: some View {
        HStack(spacing: 16) {
            // Deck icon
            Image(systemName: deck.iconName)
                .font(.title2)
                .foregroundStyle(deck.color.swiftUIColor)
                .frame(width: 40, height: 40)
                .background(deck.color.swiftUIColor.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(deck.name)
                    .font(.headline)

                Text("\(deck.cardCount) cards")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        DeckRowView(deck: Deck.mock())
    }
}
