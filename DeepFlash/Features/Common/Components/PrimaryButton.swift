//
//  PrimaryButton.swift
//  DeepFlash
//
//  Created by Claude on 3/17/26.
//

import SwiftUI

/// Reusable primary button with icon and full-width styling
struct PrimaryButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    /// Font size variant
    var size: ButtonSize = .regular

    enum ButtonSize {
        case regular
        case small

        var font: Font {
            switch self {
            case .regular: return .headline
            case .small: return .subheadline.bold()
            }
        }
    }

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(size.font)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

/// Compact rating-style button with icon on top
struct RatingButton: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption)
            }
            .foregroundStyle(isSelected ? .white : color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? color : color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

/// Secondary outlined button style
struct SecondaryButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .padding()
                .background(color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

// MARK: - Previews

#Preview("Primary Buttons") {
    VStack(spacing: 16) {
        PrimaryButton(title: "Show", icon: "eye.fill", color: .blue) {}
        PrimaryButton(title: "Try", icon: "pencil", color: .orange) {}
        PrimaryButton(title: "Submit", icon: "arrow.right.circle.fill", color: .green, size: .small) {}
    }
    .padding()
}

#Preview("Rating Buttons") {
    HStack(spacing: 8) {
        RatingButton(title: "Easy", icon: "checkmark.circle.fill", color: .green, isSelected: true) {}
        RatingButton(title: "Medium", icon: "minus.circle.fill", color: .orange, isSelected: false) {}
        RatingButton(title: "Hard", icon: "xmark.circle.fill", color: .red, isSelected: false) {}
    }
    .padding()
}

#Preview("Secondary Button") {
    SecondaryButton(title: "Study Again", color: .blue) {}
        .padding()
}
