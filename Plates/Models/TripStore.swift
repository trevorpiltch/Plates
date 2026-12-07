//
//  TripStore.swift
//  Plates
//

import Foundation
import Observation
import SwiftUI

/// All of the user's trips, saved to UserDefaults.
@Observable
final class TripStore {
	private(set) var trips: [Trip]
	var celebration: Celebration?

	@ObservationIgnored private let defaults: UserDefaults
	@ObservationIgnored private let storageKey = "plates.trips.v1"

	init(defaults: UserDefaults = .standard) {
		self.defaults = defaults
		if let data = defaults.data(forKey: storageKey),
		   let saved = try? JSONDecoder().decode([Trip].self, from: data) {
			trips = saved
		} else {
			trips = []
		}
	}

	func trip(id: Trip.ID) -> Trip? {
		trips.first { $0.id == id }
	}

	/// Creates a trip, newest first, and returns it.
	@discardableResult
	func addTrip(
		name: String,
		difficulty: Difficulty,
		isRealistic: Bool,
		center: USState,
		icon: String = Trip.defaultIcon,
		color: Color.Resolved = Trip.defaultColor
	) -> Trip {
		let trip = Trip(
			name: name,
			difficulty: difficulty,
			isRealistic: isRealistic,
			center: center,
			colorIndex: trips.count,
			icon: icon,
			color: color
		)
		trips.insert(trip, at: 0)
		save()
		return trip
	}

	func toggle(tripID: Trip.ID, at index: Int) {
		update(tripID) { trip in
			if let result = trip.toggle(at: index) { celebration = result }
		}
	}

	func redeal(tripID: Trip.ID) {
		update(tripID) { $0.redeal() }
	}

	func delete(tripID: Trip.ID) {
		trips.removeAll { $0.id == tripID }
		save()
	}

	func delete(at offsets: IndexSet) {
		trips.remove(atOffsets: offsets)
		save()
	}

	private func update(_ id: Trip.ID, _ change: (inout Trip) -> Void) {
		guard let index = trips.firstIndex(where: { $0.id == id }) else { return }
		change(&trips[index])
		save()
	}

	private func save() {
		if let data = try? JSONEncoder().encode(trips) {
			defaults.set(data, forKey: storageKey)
		}
	}
}
