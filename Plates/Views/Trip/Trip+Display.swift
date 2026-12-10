//
//  Trip+Display.swift
//  Plates
//

import SwiftUI

extension Trip {
	/// The trip's cover color.
	var tint: Color { Color(color) }
}

extension Trip.Difficulty {
	var title: String { rawValue.capitalized }

	var detail: String {
		switch self {
		case .easy: "Mostly nearby states you're likely to see."
		case .medium: "A mix of neighbors and states from farther away."
		case .hard: "Skips the closest neighbors and reaches across the country."
		}
	}

	var icon: String {
		switch self {
		case .easy: "01.circle"
		case .medium: "02.circle"
		case .hard: "03.circle"
		}
	}

	var color: Color {
		switch self {
		case .easy: .green
		case .medium: .orange
		case .hard: .red
		}
	}
}
