//
//  DeckListView.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct DeckListView: View {
    @StateObject private var viewModel: DeckListViewModel
    @State private var navigationPath = NavigationPath()

    init(viewModel: DeckListViewModel = DeckListViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading decks...")
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView(
                        "Error",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error)
                    )
                } else if viewModel.decks.isEmpty {
                    ContentUnavailableView(
                        "No Decks",
                        systemImage: "rectangle.stack",
                        description: Text("Create your first deck to get started")
                    )
                } else {
                    deckList
                }
            }
            .navigationTitle("Flashy")
            .navigationDestination(for: AppDestination.self) { destination in
                switch destination {
                case .deckDetail(let deck):
                    DeckDetailView(
                        viewModel: DeckDetailViewModel(deck: deck),
                        navigationPath: $navigationPath
                    )
                case .addCard(let deckID):
                    AddCardView(viewModel: AddCardViewModel(deckID: deckID))
                }
            }
            .task {
                await viewModel.loadDecks()
            }
        }
    }

    private var deckList: some View {
        List {
            ForEach(viewModel.decks) { deck in
                NavigationLink(value: AppDestination.deckDetail(deck)) {
                    DeckRowView(deck: deck)
                }
            }
            .onDelete { indexSet in
                Task {
                    for index in indexSet {
                        await viewModel.deleteDeck(viewModel.decks[index])
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

#Preview {
    DeckListView()
}
