//
//  USState.swift
//  Plates
//

import SwiftUI
import CoreLocation

/// A state (or DC) whose license plate can appear on a bingo card.
struct USState: Hashable, Identifiable {
	let code: String
	let name: String
	/// Approximate geographic center, used to measure how far a plate traveled.
	let latitude: Double
	let longitude: Double

	var id: String { code }

	init(_ code: String, _ name: String, _ latitude: Double, _ longitude: Double) {
		self.code = code
		self.name = name
		self.latitude = latitude
		self.longitude = longitude
	}

	var location: CLLocation { CLLocation(latitude: latitude, longitude: longitude) }

	/// Distance between the two states' centers, in meters.
	func distance(to other: USState) -> CLLocationDistance {
		location.distance(from: other.location)
	}

	/// A tint for this state's tile, rotated through a set of system colors.
	var tint: Color {
		let index = USState.all.firstIndex(of: self) ?? 0
		return USState.tints[index % USState.tints.count]
	}

	private static let tints: [Color] = [.blue, .orange, .pink, .teal, .indigo, .green, .purple, .red, .cyan, .brown]

	static let all: [USState] = [
		.init("AL", "Alabama", 32.8, -86.8),
		.init("AK", "Alaska", 64.7, -152.0),
		.init("AZ", "Arizona", 34.3, -111.7),
		.init("AR", "Arkansas", 34.9, -92.4),
		.init("CA", "California", 37.2, -119.5),
		.init("CO", "Colorado", 39.0, -105.5),
		.init("CT", "Connecticut", 41.6, -72.7),
		.init("DE", "Delaware", 39.0, -75.5),
		.init("DC", "Washington DC", 38.9, -77.0),
		.init("FL", "Florida", 28.6, -82.4),
		.init("GA", "Georgia", 32.7, -83.4),
		.init("HI", "Hawaii", 20.3, -156.4),
		.init("ID", "Idaho", 44.4, -114.6),
		.init("IL", "Illinois", 40.0, -89.2),
		.init("IN", "Indiana", 39.9, -86.3),
		.init("IA", "Iowa", 42.1, -93.5),
		.init("KS", "Kansas", 38.5, -98.4),
		.init("KY", "Kentucky", 37.5, -85.3),
		.init("LA", "Louisiana", 31.1, -92.0),
		.init("ME", "Maine", 45.4, -69.2),
		.init("MD", "Maryland", 39.0, -76.8),
		.init("MA", "Massachusetts", 42.3, -71.8),
		.init("MI", "Michigan", 44.3, -85.4),
		.init("MN", "Minnesota", 46.3, -94.3),
		.init("MS", "Mississippi", 32.7, -89.7),
		.init("MO", "Missouri", 38.4, -92.5),
		.init("MT", "Montana", 47.0, -109.6),
		.init("NE", "Nebraska", 41.5, -99.8),
		.init("NV", "Nevada", 39.3, -116.6),
		.init("NH", "New Hampshire", 43.7, -71.6),
		.init("NJ", "New Jersey", 40.2, -74.7),
		.init("NM", "New Mexico", 34.4, -106.1),
		.init("NY", "New York", 42.9, -75.5),
		.init("NC", "North Carolina", 35.6, -79.4),
		.init("ND", "North Dakota", 47.5, -100.5),
		.init("OH", "Ohio", 40.3, -82.8),
		.init("OK", "Oklahoma", 35.6, -97.5),
		.init("OR", "Oregon", 43.9, -120.6),
		.init("PA", "Pennsylvania", 40.9, -77.8),
		.init("RI", "Rhode Island", 41.7, -71.5),
		.init("SC", "South Carolina", 33.9, -80.9),
		.init("SD", "South Dakota", 44.4, -100.2),
		.init("TN", "Tennessee", 35.9, -86.4),
		.init("TX", "Texas", 31.5, -99.3),
		.init("UT", "Utah", 39.3, -111.7),
		.init("VT", "Vermont", 44.1, -72.7),
		.init("VA", "Virginia", 37.5, -78.9),
		.init("WA", "Washington", 47.4, -120.5),
		.init("WV", "West Virginia", 38.6, -80.6),
		.init("WI", "Wisconsin", 44.6, -89.9),
		.init("WY", "Wyoming", 43.0, -107.6),
	]

	static let byCode: [String: USState] = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })

	/// Matches a two-letter code or a full state name, ignoring case.
	static func matching(_ text: String) -> USState? {
		let trimmed = text.trimmingCharacters(in: .whitespaces)
		return byCode[trimmed.uppercased()] ?? all.first { $0.name.caseInsensitiveCompare(trimmed) == .orderedSame }
	}

	/// The state whose center is closest to a coordinate, if it's reasonably close to one.
	static func nearest(to location: CLLocation) -> USState? {
		let closest = all.min { $0.location.distance(from: location) < $1.location.distance(from: location) }
		guard let closest, closest.location.distance(from: location) < 600_000 else { return nil }
		return closest
	}
}
