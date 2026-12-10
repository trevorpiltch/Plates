//
//  TripStatsTests.swift
//  PlatesTests
//

import Foundation
import SwiftData
import Testing
@testable import Plates

@MainActor
struct TripStatsTests {
	let container: ModelContainer

	init() throws {
		container = try ModelContainer(for: Trip.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
	}

	/// A full card that starts with `codes`, marking the first `spotted` of them.
	/// The rest of the card is filled with other, unspotted states.
	private func makeTrip(center: String = "CA", codes: [String], spotted: Int) -> Trip {
		let filler = USState.all.map(\.code).filter { $0 != center && !codes.contains($0) }
		let plates = Array((codes + filler).prefix(Trip.size * Trip.size - 1))
		var cells = plates.enumerated().map { index, code in
			BingoCell(code: code, foundAt: index < spotted ? .now : nil)
		}
		cells.insert(BingoCell(code: center, isFree: true), at: Trip.centerIndex)
		let trip = Trip(name: "Test", difficulty: .medium, isRealistic: false, centerCode: center, cells: cells)
		container.mainContext.insert(trip)
		return trip
	}

	@Test func noTripsMeansNoStats() {
		let stats = TripStats(trips: [])

		#expect(stats.totalPlates == 0)
		#expect(stats.tripCount == 0)
		#expect(stats.seenCount == 0)
		#expect(stats.bingos == 0)
		#expect(stats.blackouts == 0)
		#expect(stats.mostSpotted == nil)
	}

	@Test func countsSightingsAcrossTripsButNotFreeSquares() {
		let first = makeTrip(codes: ["NV", "OR", "AZ"], spotted: 2)  // NV, OR
		let second = makeTrip(codes: ["NV", "WA"], spotted: 2)       // NV, WA

		let stats = TripStats(trips: [first, second])

		#expect(stats.tripCount == 2)
		#expect(stats.totalPlates == 4)
		#expect(stats.seenCodes == ["NV", "OR", "WA"])
		#expect(stats.sightingsByCode["NV"] == 2)
		#expect(stats.sightingsByCode["CA"] == nil)
	}

	@Test func mostSpottedPicksTheHighestCount() throws {
		let trips = [
			makeTrip(codes: ["NV", "OR"], spotted: 2),
			makeTrip(codes: ["NV"], spotted: 1),
		]

		let mostSpotted = try #require(TripStats(trips: trips).mostSpotted)
		#expect(mostSpotted.state.code == "NV")
		#expect(mostSpotted.count == 2)
	}

	@Test func mostSpottedBreaksTiesAlphabetically() throws {
		let trip = makeTrip(codes: ["WA", "AZ", "OR"], spotted: 3)

		let mostSpotted = try #require(TripStats(trips: [trip]).mostSpotted)
		#expect(mostSpotted.state.code == "AZ")
	}

	@Test func farthestIsMeasuredFromHome() throws {
		let trip = makeTrip(codes: ["NV", "ME", "OR"], spotted: 3)
		let home = USState.byCode["CA"]!

		let farthest = try #require(TripStats(trips: [trip]).farthest(from: home))
		#expect(farthest.state.code == "ME")
		#expect(farthest.distance.converted(to: .meters).value == home.distance(to: USState.byCode["ME"]!))
	}

	@Test func farthestIsNilWithNoSightings() {
		let trip = makeTrip(codes: ["NV"], spotted: 0)

		#expect(TripStats(trips: [trip]).farthest(from: USState.byCode["CA"]!) == nil)
	}

	@Test func countsBingosAndBlackouts() {
		let blackout = Trip(name: "Done", difficulty: .easy, isRealistic: false, center: USState.byCode["CA"]!)
		container.mainContext.insert(blackout)
		for index in blackout.cells.indices { _ = blackout.toggle(at: index) }

		let oneRow = Trip(name: "Row", difficulty: .easy, isRealistic: false, center: USState.byCode["CA"]!)
		container.mainContext.insert(oneRow)
		for index in 0..<5 { _ = oneRow.toggle(at: index) }

		let stats = TripStats(trips: [blackout, oneRow])

		#expect(stats.blackouts == 1)
		#expect(stats.bingos == Trip.lines.count + 1)
	}

	@Test func stateCountIncludesDC() {
		#expect(TripStats.stateCount == 51)
	}
}
