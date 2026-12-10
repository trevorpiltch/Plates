//
//  TripsView.swift
//  Plates
//

import SwiftData
import SwiftUI

/// Home screen: every trip as a cover card, active trips first.
struct TripsView: View {
	@Query(filter: #Predicate<Trip> { $0.isActive }, sort: \Trip.createdAt, order: .reverse)
	private var activeTrips: [Trip]

	@Query(filter: #Predicate<Trip> { $0.isActive == false }, sort: \Trip.createdAt, order: .reverse)
	private var archivedTrips: [Trip]

	@State private var path: [Trip] = []
	@State private var showNewTrip = false
	@State private var showSettings = false
	@State private var query = ""

	var body: some View {
		NavigationStack(path: $path) {
			List {
				TripSection(title: "Active", trips: activeTrips.search(query))
				TripSection(title: "Archived", trips: archivedTrips.search(query))
			}
			.listStyle(.plain)
			.background(Color(.systemGroupedBackground))
			.scrollContentBackground(.hidden)
			.overlay {
				if activeTrips.isEmpty && archivedTrips.isEmpty {
					ContentUnavailableView {
						Label("No Trips Yet", systemImage: "car.side")
					} description: {
						Text("Start a trip to deal your first bingo card.")
					} actions: {
						Button("New Trip") { showNewTrip = true }
							.buttonStyle(.borderedProminent)
					}
				}
			}
			.navigationTitle("Trips")
			.navigationDestination(for: Trip.self) { trip in
				TripDetailView(trip: trip)
			}
			.searchable(text: $query)
			.toolbar {
				ToolbarItem(placement: .topBarLeading) {
					Button("Settings", systemImage: "gearshape") { showSettings = true }
				}
				ToolbarItem(placement: .topBarTrailing) {
					Button("New Trip", systemImage: "plus") { showNewTrip = true }
				}
			}
			.sheet(isPresented: $showNewTrip) {
				TripFormView { trip in
					path.append(trip)
				}
			}
			.sheet(isPresented: $showSettings) {
				SettingsView()
			}
		}
	}
}

/// A titled group of trip cards, hidden when empty. Swipe to delete.
private struct TripSection: View {
	let title: LocalizedStringKey
	let trips: [Trip]

	@Environment(\.modelContext) private var modelContext

	var body: some View {
		if !trips.isEmpty {
			Section {
				ForEach(trips) { trip in
					TripRow(trip: trip)
				}
				.onDelete(perform: delete)
			} header: {
				Text(title)
			}
		}
	}

	/// `offsets` index into this section's `trips`, not every trip.
	private func delete(at offsets: IndexSet) {
		for index in offsets {
			modelContext.delete(trips[index])
		}
	}
}

/// A trip's cover card that opens the trip.
private struct TripRow: View {
	let trip: Trip

	var body: some View {
		NavigationLink(value: trip) {
			TripCover(trip: trip)
		}
		.navigationLinkIndicatorVisibility(.hidden)
		.listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
		.listRowBackground(Color.clear)
		.listRowSeparator(.hidden)
	}
}

#Preview {
	TripsView()
		.modelContainer(for: Trip.self, inMemory: true)
}
