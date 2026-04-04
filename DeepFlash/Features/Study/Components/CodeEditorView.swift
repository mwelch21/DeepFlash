//
//  CodeEditorView.swift
//  DeepFlash
//
//  Created by Claude on 3/17/26.
//

import SwiftUI

/// A code editor-style input view with language selector
/// Uses monospace font and dark theme styling
struct CodeEditorView: View {
    @Binding var code: String
    @Binding var language: CodeLanguage

    var body: some View {
        VStack(spacing: 0) {
            // Language selector header
            languageHeader

            // Code input area
            codeInputArea
        }
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var languageHeader: some View {
        HStack {
            Menu {
                ForEach(CodeLanguage.allCases, id: \.self) { lang in
                    Button {
                        language = lang
                    } label: {
                        Label(lang.displayName, systemImage: lang.iconName)
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: language.iconName)
                    Text(language.displayName)
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                }
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.8))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            Spacer()
        }
        .padding(10)
        .background(Color(white: 0.15))
    }

    private var codeInputArea: some View {
        TextEditor(text: $code)
            .font(.system(.body, design: .monospaced))
            .foregroundStyle(.white)
            .scrollContentBackground(.hidden)
            .padding(12)
            .frame(minHeight: 120)
    }
}

// MARK: - Preview

#Preview {
    struct PreviewWrapper: View {
        @State private var code = "def hello():\n    print(\"Hello, World!\")"
        @State private var language: CodeLanguage = .python

        var body: some View {
            CodeEditorView(code: $code, language: $language)
                .padding()
                .background(Color(.systemGray6))
        }
    }

    return PreviewWrapper()
}
