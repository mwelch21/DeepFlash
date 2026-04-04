//
//  LayeredDrillFormView.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct LayeredDrillFormView: View {
    @Binding var rootQuestion: String
    @Binding var rootAnswer: String
    @Binding var layers: [DrillLayerInput]
    let onAddLayer: () -> Void
    let onRemoveLayer: (Int) -> Void

    var body: some View {
        Section("Root Question") {
            TextField("Main question", text: $rootQuestion, axis: .vertical)
                .lineLimit(2...4)
            TextField("Main answer", text: $rootAnswer, axis: .vertical)
                .lineLimit(2...4)
        }

        Section {
            ForEach(layers.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Layer \(index + 1)")
                            .font(.headline)
                        Spacer()
                        Button(role: .destructive) {
                            onRemoveLayer(index)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }

                    TextField("Sub-question", text: $layers[index].question)
                    TextField("Sub-answer", text: $layers[index].answer)
                }
                .padding(.vertical, 4)
            }

            Button {
                onAddLayer()
            } label: {
                Label("Add Drill Layer", systemImage: "plus.circle")
            }
        } header: {
            Text("Drill-Down Layers")
        } footer: {
            Text("Add sub-questions that dig deeper into the topic")
        }
    }
}

#Preview {
    Form {
        LayeredDrillFormView(
            rootQuestion: .constant(""),
            rootAnswer: .constant(""),
            layers: .constant([]),
            onAddLayer: {},
            onRemoveLayer: { _ in }
        )
    }
}
