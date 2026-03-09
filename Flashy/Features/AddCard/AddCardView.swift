//
//  AddCardView.swift
//  Flashy
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct AddCardView: View {
    @StateObject private var viewModel: AddCardViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: AddCardViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Form {
            // Card type picker
            Section("Card Type") {
                Picker("Type", selection: $viewModel.selectedCardType) {
                    ForEach([FlashcardType.basicQA, .layeredDrill], id: \.self) { type in
                        Label(type.displayName, systemImage: type.iconName)
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }

            // Content fields based on type
            switch viewModel.selectedCardType {
            case .basicQA:
                BasicQAFormView(
                    question: $viewModel.question,
                    answer: $viewModel.answer
                )
            case .layeredDrill:
                LayeredDrillFormView(
                    rootQuestion: $viewModel.rootQuestion,
                    rootAnswer: $viewModel.rootAnswer,
                    layers: $viewModel.layers,
                    onAddLayer: { viewModel.addLayer() },
                    onRemoveLayer: { viewModel.removeLayer(at: $0) }
                )
            }

            // Metadata section
            Section("Settings") {
                Picker("Difficulty", selection: $viewModel.difficulty) {
                    ForEach(DifficultyLevel.allCases, id: \.self) { level in
                        Text(level.displayName).tag(level)
                    }
                }

                TextField("Tags (comma separated)", text: $viewModel.tags)
            }

            // Save button
            Section {
                Button {
                    Task {
                        await viewModel.saveCard()
                    }
                } label: {
                    if viewModel.isSaving {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Save Card")
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(!viewModel.isFormValid || viewModel.isSaving)
            }
        }
        .navigationTitle("Add Card")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onChange(of: viewModel.didSaveSuccessfully) { _, success in
            if success {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddCardView(viewModel: AddCardViewModel(deckID: UUID()))
    }
}
