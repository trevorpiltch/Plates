//
//  StatsTotals.swift
//  Plates
//

import SwiftUI

/// Two-column grid of all-time counts.
struct StatsTotals: View {
	let totalPlates: Int
	let tripCount: Int
	let bingos: Int
	let blackouts: Int

	private static let columns = [GridItem(.flexible()), GridItem(.flexible())]

	var body: some View {
		LazyVGrid(columns: Self.columns, spacing: 12) {
			StatTile(value: totalPlates, label: "Plates Spotted", icon: "eye.fill", color: .blue)
			StatTile(value: tripCount, label: "Trips", icon: "car.fill", color: .platesGreen)
			StatTile(value: bingos, label: "Bingos", icon: "trophy.fill", color: .orange)
			StatTile(value: blackouts, label: "Blackouts", icon: "star.circle.fill", color: .purple)
		}
	}
}

struct StatTile: View {
	let value: Int
	let label: LocalizedStringKey
	let icon: String
	let color: Color

	var body: some View {
		VStack(alignment: .leading, spacing: 6) {
			RoundedRectImageItem(imageName: icon, color: color, size: 32)

			Text(value, format: .number)
				.font(.system(.title, design: .rounded).weight(.bold))
				.contentTransition(.numericText())

			Text(label)
				.font(.subheadline)
				.foregroundStyle(.secondary)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding()
		.background(Color(uiColor: .tertiarySystemFill), in: .rect(cornerRadius: 24))
		.accessibilityElement(children: .combine)
	}
}

#Preview {
	StatsTotals(totalPlates: 142, tripCount: 6, bingos: 9, blackouts: 1)
		.padding()
}
