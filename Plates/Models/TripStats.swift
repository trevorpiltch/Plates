//
//  TripStats.swift
//  Plates
//

import Foundation

/// All-time numbers, worked out from every saved trip.
struct TripStats: Equatable {
	/// How many times a state's plate has been spotted.
	struct StateTally: Equatable {
		let state: USState
		let count: Int
	}

	/// A spotted state and how far it is from home.
	struct StateDistance: Equatable {
		let state: USState
		let distance: Measurement<UnitLength>
	}

	/// Plates spotted per state code across every trip. Free squares don't count.
	let sightingsByCode: [String: Int]
	let totalPlates: Int
	let tripCount: Int
	let bingos: Int
	let blackouts: Int

	init(trips: [Trip]) {
		var counts: [String: Int] = [:]
		for trip in trips {
			for cell in trip.cells where cell.foundAt != nil {
				counts[cell.code, default: 0] += 1
			}
		}

		sightingsByCode = counts
		totalPlates = counts.values.reduce(0, +)
		tripCount = trips.count
		bingos = trips.reduce(0) { $0 + $1.completedLines.count }
		blackouts = trips.count(where: \.isBlackout)
	}

	static let stateCount = USState.all.count

	var seenCodes: Set<String> { Set(sightingsByCode.keys) }
	var seenCount: Int { sightingsByCode.count }

	/// The state spotted most often. Ties go to the earlier code alphabetically so the result is stable.
	var mostSpotted: StateTally? {
		sightingsByCode
			.compactMap { code, count in USState.byCode[code].map { StateTally(state: $0, count: count) } }
			.max { lhs, rhs in
				lhs.count == rhs.count ? lhs.state.code > rhs.state.code : lhs.count < rhs.count
			}
	}

	/// The spotted state farthest from `home`.
	func farthest(from home: USState) -> StateDistance? {
		sightingsByCode.keys
			.compactMap { USState.byCode[$0] }
			.max { home.distance(to: $0) < home.distance(to: $1) }
			.map { StateDistance(state: $0, distance: Measurement(value: home.distance(to: $0), unit: .meters)) }
	}
}
