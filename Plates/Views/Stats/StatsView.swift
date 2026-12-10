//
//  StatsView.swift
//  Plates
//
//  Created by Trevor Piltch on 12/9/26.
//

import SwiftData
import SwiftUI

/// All-time stats across every saved trip.
struct StatsView: View {
	@Query private var trips: [Trip]
	@AppStorage("homeState") private var homeStateCode = ""

	var body: some View {
		NavigationStack {
			Group {
				if trips.isEmpty {
					ContentUnavailableView(
						"No Stats Yet",
						systemImage: "square.grid.3x3",
						description: Text("Spot some plates on a trip and your all-time numbers will show up here.")
					)
				} else {
					StatsContent(stats: TripStats(trips: trips), homeState: USState.byCode[homeStateCode])
				}
			}
			.background(Color(.systemGroupedBackground))
			.navigationTitle("Stats")
		}
	}
}

private struct StatsContent: View {
	let stats: TripStats
	let homeState: USState?

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 8) {
				StatesSeenCard(seenCount: stats.seenCount, totalCount: TripStats.stateCount)
					.padding(.top)

				StatsSectionHeader(title: "TOTALS")
				StatsTotals(
					totalPlates: stats.totalPlates,
					tripCount: stats.tripCount,
					bingos: stats.bingos,
					blackouts: stats.blackouts
				)

				StatsSectionHeader(title: "HIGHLIGHTS")
				StatsHighlights(
					farthest: homeState.flatMap(stats.farthest(from:)),
					hasHomeState: homeState != nil,
					mostSpotted: stats.mostSpotted
				)

				StatsSectionHeader(title: "ALL STATES")
				StateGrid(seenCodes: stats.seenCodes)
			}
			.padding([.horizontal, .bottom])
		}
	}
}

private struct StatsSectionHeader: View {
	let title: LocalizedStringKey

	var body: some View {
		Text(title)
			.font(.subheadline)
			.foregroundStyle(.secondary)
			.padding(.top)
	}
}

#Preview("With trips", traits: .modifier(SampleTrips())) {
	StatsView()
}

#Preview("Empty") {
	StatsView()
		.modelContainer(for: Trip.self, inMemory: true)
}

/// An in-memory store with a couple of partly played trips.
private struct SampleTrips: PreviewModifier {
	static func makeSharedContext() throws -> ModelContainer {
		let container = try ModelContainer(for: Trip.self, configurations: .init(isStoredInMemoryOnly: true))
		let center = USState.byCode["CA"]!
		for (name, difficulty) in [("Summer Road Trip", Trip.Difficulty.easy), ("Cross Country", .hard)] {
			let trip = Trip(name: name, difficulty: difficulty, isRealistic: false, center: center, colorIndex: 0)
			for index in stride(from: 0, to: trip.cells.count, by: 2) {
				_ = trip.toggle(at: index)
			}
			container.mainContext.insert(trip)
		}
		return container
	}

	func body(content: Content, context: ModelContainer) -> some View {
		content.modelContainer(context)
	}
}
