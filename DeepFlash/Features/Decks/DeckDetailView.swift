//
//  DeckDetailView.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct DeckDetailView: View {
    @StateObject private var viewModel: DeckDetailViewModel
    @Binding var navigationPath: NavigationPath

    init(deck: Deck, navigationPath: Binding<NavigationPath>) {
        _viewModel = StateObject(wrappedValue: DeckDetailViewModel(deck: deck))
        _navigationPath = navigationPath
    }

    var body: some View {
        List {
            // Stats section
            Section {
                HStack {
                    StatView(title: "Total", value: "\(viewModel.deck.cardCount)", icon: "rectangle.stack")
                    Divider()
                    StatView(title: "Basic", value: "\(viewModel.deck.basicQACount)", icon: "rectangle.on.rectangle")
                    Divider()
                    StatView(title: "Drill", value: "\(viewModel.deck.layeredDrillCount)", icon: "square.stack.3d.down.right")
                }
            }

            // Cards section
            Section("Cards") {
                if viewModel.deck.cards.isEmpty {
                    ContentUnavailableView(
                        "No Cards",
                        systemImage: "rectangle.on.rectangle.slash",
                        description: Text("Tap + to add your first card")
                    )
                } else {
                    ForEach(viewModel.deck.cards) { card in
                        NavigationLink(value: AppDestination.cardDetail(card)) {
                            CardRowView(card: card)
                        }
                    }
                    .onDelete { indexSet in
                        Task {
                            for index in indexSet {
                                await viewModel.deleteCard(viewModel.deck.cards[index])
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(viewModel.deck.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 16) {
                    // Study button
                    if !viewModel.deck.cards.isEmpty {
                        NavigationLink(value: AppDestination.studySession(viewModel.deck)) {
                            Image(systemName: "play.fill")
                        }
                    }

                    // Add card button
                    NavigationLink(value: AppDestination.addCard(deckID: viewModel.deck.id)) {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .refreshable {
            await viewModel.refreshDeck()
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

struct StatView: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        DeckDetailView(
            deck: Deck.mock(),
            navigationPath: .constant(NavigationPath())
        )
    }
}
