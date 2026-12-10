//
//  Theme.swift
//  Plates
//

import SwiftUI

extension Color {
	/// Matches the launch screen so the splash picks up seamlessly.
	static let splashGreen = Color("LaunchBackground")
	static let platesGreen = Color(red: 0, green: 0.40, blue: 0)
}

extension Trip {
	private static let gradients: [[Color]] = [
		[.platesGreen, .teal],
		[.blue, .indigo],
		[.orange, .pink],
		[.purple, .indigo],
		[.red, .orange],
		[.teal, .cyan],
	]

	/// Cover gradient for the trip's card, rotated by creation order.
	var gradient: LinearGradient {
		LinearGradient(colors: Self.gradients[colorIndex % Self.gradients.count], startPoint: .topLeading, endPoint: .bottomTrailing)
	}
}

/// A state's two-letter code in a tinted rounded square, like a Settings icon.
struct StateIcon: View {
	let state: USState
	var size: CGFloat = 34

	var body: some View {
		Text(state.code)
			.font(.system(size: size * 0.4, weight: .bold, design: .rounded))
			.foregroundStyle(.white)
			.frame(width: size, height: size)
			.background(state.tint.gradient, in: .rect(cornerRadius: size * 0.24))
	}
}
