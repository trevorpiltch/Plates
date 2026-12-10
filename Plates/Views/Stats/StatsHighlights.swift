//
//  StatsHighlights.swift
//  Plates
//

import SwiftUI

/// Standout sightings: the farthest plate from home and the most spotted state.
struct StatsHighlights: View {
	let farthest: TripStats.StateDistance?
	let hasHomeState: Bool
	let mostSpotted: TripStats.StateTally?

	var body: some View {
		VStack {
			RowItem(size: .small, icon: "location.north.line.fill", label: "Farthest Plate", color: .teal) {
				FarthestPlateValue(farthest: farthest, hasHomeState: hasHomeState)
					.highlightValueStyle()
			}

			Divider()

			RowItem(size: .small, icon: "flame.fill", label: "Most Spotted", color: .red) {
				MostSpottedValue(mostSpotted: mostSpotted)
					.highlightValueStyle()
			}
		}
		.section()
	}
}

private struct FarthestPlateValue: View {
	let farthest: TripStats.StateDistance?
	let hasHomeState: Bool

	var body: some View {
		if let farthest {
			Text(
				"\(farthest.state.name) · \(farthest.distance, format: .measurement(width: .abbreviated, usage: .road))",
				comment: "Farthest plate: state name and its distance from home."
			)
		} else if hasHomeState {
			Text(verbatim: "—")
		} else {
			Text("Set a home state")
		}
	}
}

private struct MostSpottedValue: View {
	let mostSpotted: TripStats.StateTally?

	var body: some View {
		if let mostSpotted {
			Text(
				"\(mostSpotted.state.name) · \(mostSpotted.count)×",
				comment: "Most spotted state: state name and how many times it was spotted."
			)
		} else {
			Text(verbatim: "—")
		}
	}
}

private extension View {
	func highlightValueStyle() -> some View {
		foregroundStyle(.secondary)
			.lineLimit(1)
			.minimumScaleFactor(0.8)
	}
}

#Preview {
	StatsHighlights(
		farthest: .init(state: USState.byCode["HI"]!, distance: .init(value: 4_000, unit: .kilometers)),
		hasHomeState: true,
		mostSpotted: .init(state: USState.byCode["NY"]!, count: 12)
	)
	.padding()
}
