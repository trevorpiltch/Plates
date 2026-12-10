//
//  TripTests.swift
//  PlatesTests
//

import Foundation
import SwiftData
import Testing
@testable import Plates

@MainActor
struct TripTests {
	let container: ModelContainer
	let california = USState.byCode["CA"]!

	init() throws {
		container = try ModelContainer(for: Trip.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
	}

	private func makeTrip(difficulty: Trip.Difficulty = .medium, realistic: Bool = false) -> Trip {
		let trip = Trip(name: "Test", difficulty: difficulty, isRealistic: realistic, center: california)
		container.mainContext.insert(trip)
		return trip
	}

	/// Marks every plate in `indices`, returning the last celebration.
	@discardableResult
	private func mark(_ indices: some Sequence<Int>, on trip: Trip) -> Celebration? {
		var last: Celebration?
		for index in indices { last = trip.toggle(at: index) }
		return last
	}

	// MARK: Dealing

	@Test(arguments: Trip.Difficulty.allCases, [false, true])
	func dealFillsTheCardWithUniqueStates(difficulty: Trip.Difficulty, realistic: Bool) {
		let cells = Trip.deal(center: california, difficulty: difficulty, realistic: realistic)

		#expect(cells.count == Trip.size * Trip.size)
		#expect(Set(cells.map(\.code)).count == cells.count)
		#expect(cells.allSatisfy { $0.foundAt == nil })
	}

	@Test func centerSquareIsTheFreeHomeState() {
		let cells = Trip.deal(center: california, difficulty: .medium, realistic: false)

		#expect(cells[Trip.centerIndex].code == "CA")
		#expect(cells[Trip.centerIndex].isFree)
		#expect(cells.filter(\.isFree).count == 1)
	}

	@Test func easyOnlyDealsNearbyStates() {
		let nearest28 = Set(statesByDistance(from: california).prefix(28).map(\.code))
		let cells = Trip.deal(center: california, difficulty: .easy, realistic: false)

		#expect(cells.filter { !$0.isFree }.allSatisfy { nearest28.contains($0.code) })
	}

	@Test func hardSkipsTheClosestNeighbors() {
		let nearest8 = Set(statesByDistance(from: california).prefix(8).map(\.code))
		let cells = Trip.deal(center: california, difficulty: .hard, realistic: false)

		#expect(cells.allSatisfy { !nearest8.contains($0.code) })
	}

	@Test func realisticPutsNearerStatesOnTheInnerRing() throws {
		let cells = Trip.deal(center: california, difficulty: .medium, realistic: true)
		let distance = { (index: Int) in california.distance(to: USState.byCode[cells[index].code]!) }
		let indices = cells.indices.filter { $0 != Trip.centerIndex }

		let farthestInner = try #require(indices.filter { Trip.ring(of: $0) == 1 }.map(distance).max())
		let nearestOuter = try #require(indices.filter { Trip.ring(of: $0) == 2 }.map(distance).min())
		#expect(farthestInner <= nearestOuter)
	}

	@Test(arguments: [(12, 0), (6, 1), (18, 1), (0, 2), (24, 2), (2, 2)])
	func ringMeasuresStepsFromTheCenter(index: Int, ring: Int) {
		#expect(Trip.ring(of: index) == ring)
	}

	// MARK: Toggling

	@Test func togglingMarksAndUnmarksAPlate() {
		let trip = makeTrip()

		_ = trip.toggle(at: 0)
		#expect(trip.cells[0].foundAt != nil)
		#expect(trip.spottedCount == 1)

		_ = trip.toggle(at: 0)
		#expect(trip.cells[0].foundAt == nil)
		#expect(trip.spottedCount == 0)
	}

	@Test func theFreeSquareCannotBeToggled() {
		let trip = makeTrip()

		#expect(trip.toggle(at: Trip.centerIndex) == nil)
		#expect(trip.cells[Trip.centerIndex].foundAt == nil)
	}

	@Test func outOfRangeIndicesAreIgnored() {
		let trip = makeTrip()

		#expect(trip.toggle(at: -1) == nil)
		#expect(trip.toggle(at: 25) == nil)
		#expect(trip.spottedCount == 0)
	}

	@Test func completingARowIsABingo() {
		let trip = makeTrip()

		#expect(mark(0..<4, on: trip) == nil)
		#expect(trip.toggle(at: 4) == .bingo(lines: 1))
		#expect(trip.completedLines == [[0, 1, 2, 3, 4]])
		#expect(trip.winningIndices == [0, 1, 2, 3, 4])
	}

	@Test func theFreeSquareCountsTowardALine() {
		let trip = makeTrip()

		// Middle row: 10, 11, [12 free], 13, 14.
		#expect(mark([10, 11, 13, 14], on: trip) == .bingo(lines: 1))
	}

	@Test func eachNewLineCelebratesOnce() {
		let trip = makeTrip()
		mark(0..<5, on: trip)

		// A plate that doesn't finish another line isn't celebrated again.
		#expect(trip.toggle(at: 5) == nil)
		#expect(mark(6..<10, on: trip) == .bingo(lines: 2))
	}

	@Test func reMarkingAPlateThatFinishesALineCelebratesAgain() {
		let trip = makeTrip()
		mark(0..<5, on: trip)

		_ = trip.toggle(at: 4)
		#expect(trip.completedLines.isEmpty)
		#expect(trip.toggle(at: 4) == .bingo(lines: 1))
	}

	@Test func markingEveryPlateIsABlackout() {
		let trip = makeTrip()
		let plates = trip.cells.indices.filter { $0 != Trip.centerIndex }

		#expect(mark(plates, on: trip) == .blackout)
		#expect(trip.isBlackout)
		#expect(trip.completedLines.count == Trip.lines.count)
	}

	@Test func archivedTripsCannotBeToggled() {
		let trip = makeTrip()
		_ = trip.toggle(at: 0)
		trip.isActive = false

		#expect(trip.toggle(at: 0) == nil)
		#expect(trip.toggle(at: 1) == nil)
		#expect(trip.cells[0].foundAt != nil, "Spotted plates stay marked while archived")
		#expect(trip.spottedCount == 1)
	}

	@Test func reactivatedTripsCanBeToggledAgain() {
		let trip = makeTrip()
		trip.isActive = false
		trip.isActive = true

		_ = trip.toggle(at: 0)
		#expect(trip.spottedCount == 1)
	}

	// MARK: Changing the board

	@Test func redealClearsSpottedPlates() {
		let trip = makeTrip()
		mark(0..<5, on: trip)

		trip.redeal()

		#expect(trip.spottedCount == 0)
		#expect(trip.celebratedLines == 0)
		#expect(trip.cells[Trip.centerIndex].code == "CA")
	}

	@Test func changeBoardAppliesNewSettings() {
		let trip = makeTrip(difficulty: .easy)
		let newYork = USState.byCode["NY"]!
		mark(0..<3, on: trip)

		trip.changeBoard(difficulty: .hard, isRealistic: true, center: newYork)

		#expect(trip.difficulty == .hard)
		#expect(trip.isRealistic)
		#expect(trip.centerCode == "NY")
		#expect(trip.cells[Trip.centerIndex].code == "NY")
		#expect(trip.spottedCount == 0)
	}

	// MARK: Helpers

	private func statesByDistance(from center: USState) -> [USState] {
		USState.all
			.filter { $0 != center }
			.sorted { center.distance(to: $0) < center.distance(to: $1) }
	}
}
