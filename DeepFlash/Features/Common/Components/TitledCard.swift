//
//  TitledCard.swift
//  DeepFlash
//
//  Created by Claude on 3/17/26.
//

import SwiftUI

/// Reusable card component with title, icon, and colored background
/// Used throughout the app for consistent card-style sections
struct TitledCard<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(color)

            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// Convenience initializer for simple text content
extension TitledCard where Content == Text {
    init(title: String, icon: String, color: Color, text: String) {
        self.title = title
        self.icon = icon
        self.color = color
        self.content = {
            Text(text)
                .font(.title3)
        }
    }
}

/// Card with code-style content (monospace, dark background)
struct CodeCard: View {
    let title: String
    let icon: String
    let color: Color
    let code: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(color)

            Text(code)
                .font(.system(.body, design: .monospaced))
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(white: 0.12))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// Simple info card with secondary styling (used for metadata)
struct InfoCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            content()
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Previews

#Preview("Titled Card") {
    VStack(spacing: 16) {
        TitledCard(title: "Question", icon: "questionmark.circle.fill", color: .blue) {
            Text("What is SwiftUI?")
                .font(.title3)
        }

        TitledCard(title: "Answer", icon: "checkmark.circle.fill", color: .green, text: "A declarative UI framework")

        CodeCard(
            title: "Code Answer",
            icon: "checkmark.circle.fill",
            color: .green,
            code: "func hello() {\n    print(\"Hello\")\n}"
        )

        InfoCard(title: "Details", icon: "info.circle") {
            HStack(spacing: 16) {
                Label("Basic Q&A", systemImage: "rectangle.on.rectangle")
                    .font(.caption)
                Label("Medium", systemImage: "gauge.medium")
                    .font(.caption)
            }
        }
    }
    .padding()
}
