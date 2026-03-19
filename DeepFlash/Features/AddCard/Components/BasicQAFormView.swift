//
//  BasicQAFormView.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/5/26.
//

import SwiftUI

struct BasicQAFormView: View {
    @Binding var question: String
    @Binding var answer: String

    var body: some View {
        Section("Question") {
            TextField("Enter your question", text: $question, axis: .vertical)
                .lineLimit(3...6)
        }

        Section("Answer") {
            TextField("Enter the answer", text: $answer, axis: .vertical)
                .lineLimit(3...6)
        }
    }
}

#Preview {
    Form {
        BasicQAFormView(question: .constant(""), answer: .constant(""))
    }
}
