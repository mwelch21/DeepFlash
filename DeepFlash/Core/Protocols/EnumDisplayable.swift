//
//  EnumDisplayable.swift
//  DeepFlash
//
//  Created by Claude on 3/17/26.
//

import SwiftUI

/// Protocol for enums that have display properties for UI rendering
/// Reduces duplication across DifficultyLevel, StudyRating, FlashcardType, etc.
protocol EnumDisplayable {
    /// Human-readable name for display in UI
    var displayName: String { get }

    /// SF Symbol name for icons
    var iconName: String { get }
}

/// Extended protocol for enums that also have associated colors
protocol ColoredEnumDisplayable: EnumDisplayable {
    /// Color associated with this value
    var color: Color { get }
}
