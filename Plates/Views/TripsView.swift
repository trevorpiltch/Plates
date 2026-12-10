//
//  TripsView.swift
//  Plates
//

import SwiftData
import SwiftUI

/// Home screen: every trip as a cover card.
struct TripsView: View {
	@Environment(\.modelContext) private var modelContext
	@Query(sort: \Trip.createdAt, order: .reverse) private var trips: [Trip]

	@State private var path: [Trip] = []
	@State private var showNewTrip = false
	@State private var showSettings = false

	var body: some View {
		NavigationStack(path: $path) {
			List {
				Section {
					ForEach(trips.filter { $0.isActive }) { trip in
						NavigationLink(value: trip) {
							TripCover(trip: trip)
						}
						.navigationLinkIndicatorVisibility(.hidden)
						.listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
						.listRowBackground(Color.clear)
						.listRowSeparator(.hidden)
					}
					.onDelete(perform: deleteTrips)
				} header: {
					Text("Active")
				}
				
				Section {
					ForEach(trips.filter { !$0.isActive }) { trip in
						NavigationLink(value: trip) {
							TripCover(trip: trip)
						}
						.navigationLinkIndicatorVisibility(.hidden)
						.listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
						.listRowBackground(Color.clear)
						.listRowSeparator(.hidden)
					}
					.onDelete(perform: deleteTrips)
				} header: {
					Text("Archived")
				}
			}
			.listStyle(.plain)
			.background(Color(.systemGroupedBackground))
			.scrollContentBackground(.hidden)
			.overlay {
				if trips.isEmpty {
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
			.toolbar {
				ToolbarItem(placement: .topBarLeading) {
					Button("Settings", systemImage: "gearshape") { showSettings = true }
				}
				ToolbarItem(placement: .topBarTrailing) {
					Button("New Trip", systemImage: "plus") { showNewTrip = true }
				}
			}
			.sheet(isPresented: $showNewTrip) {
				NewTripView { trip in
					path.append(trip)
				}
			}
			.sheet(isPresented: $showSettings) {
				SettingsView()
			}
		}
	}

	private func deleteTrips(at offsets: IndexSet) {
		for index in offsets {
			modelContext.delete(trips[index])
		}
	}
}

#Preview {
	TripsView()
		.modelContainer(for: Trip.self, inMemory: true)
}
