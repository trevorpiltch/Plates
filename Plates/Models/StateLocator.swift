//
//  StateLocator.swift
//  Plates
//

import CoreLocation
import MapKit
import Observation

/// Finds which US state the device is currently in, for realistic mode.
@MainActor
@Observable
final class StateLocator {
	enum Status: Equatable {
		case idle
		case locating
		case found(USState)
		case failed(String)
	}

	private(set) var status: Status = .idle

	var hasResult: Bool {
		if case .found = status { return true }
		return false
	}

	func locate() async {
		status = .locating
		do {
			let location = try await currentLocation()
			if let state = await Self.state(at: location) {
				status = .found(state)
			} else {
				status = .failed("Not in the US")
			}
		} catch LocatorError.denied {
			status = .failed("Location off")
		} catch {
			status = .failed("Unavailable")
		}
	}

	private enum LocatorError: Error { case denied, timedOut }

	/// One location fix, asking for When In Use permission if needed. Gives up after 15 seconds.
	private func currentLocation() async throws -> CLLocation {
		let session = CLServiceSession(authorization: .whenInUse)
		defer { session.invalidate() }

		return try await withThrowingTaskGroup(of: CLLocation.self) { group in
			group.addTask {
				for try await update in CLLocationUpdate.liveUpdates() {
					if let location = update.location { return location }
					if update.authorizationDenied || update.authorizationDeniedGlobally { throw LocatorError.denied }
				}
				throw LocatorError.timedOut
			}
			group.addTask {
				try await Task.sleep(for: .seconds(15))
				throw LocatorError.timedOut
			}
			let location = try await group.next()!
			group.cancelAll()
			return location
		}
	}

	/// Reverse geocodes to a state ("Cupertino, CA" → California), falling back to the nearest state center.
	private static func state(at location: CLLocation) async -> USState? {
		if let request = MKReverseGeocodingRequest(location: location),
		   let item = try? await request.mapItems.first,
		   let city = item.addressRepresentations?.cityWithContext(.short),
		   let region = city.split(separator: ",").last,
		   let state = USState.matching(String(region)) {
			return state
		}
		return USState.nearest(to: location)
	}
}
