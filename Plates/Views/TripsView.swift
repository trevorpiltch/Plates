//
//  TripsView.swift
//  Plates
//

import SwiftUI

/// Home screen: every trip as a cover card.
struct TripsView: View {
	let store: TripStore

	@State private var path: [Trip.ID] = []
	@State private var showNewTrip = false
	@State private var showSettings = false

	var body: some View {
		NavigationStack(path: $path) {
			List {
				ForEach(store.trips) { trip in
					NavigationLink(value: trip.id) {
						TripCover(trip: trip)
					}
					.navigationLinkIndicatorVisibility(.hidden)
					.listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
					.listRowBackground(Color.clear)
					.listRowSeparator(.hidden)
				}
				.onDelete(perform: store.delete)
			}
			.listStyle(.plain)
			.background(Color(.systemGroupedBackground))
			.scrollContentBackground(.hidden)
			.overlay {
				if store.trips.isEmpty {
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
			.navigationDestination(for: Trip.ID.self) { id in
				TripDetailView(store: store, tripID: id)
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
				NewTripView(store: store) { trip in
					path.append(trip.id)
				}
			}
			.sheet(isPresented: $showSettings) {
				SettingsView()
			}
		}
	}
}

/// Trip cover card: gradient, name, and a few details.
struct TripCover: View {
	let trip: Trip
	var height: CGFloat = 170

	private var color: Color { trip.tint }
	private var icon: String { trip.icon }

	var body: some View {
		ZStack(alignment: .bottomLeading) {
			LinearGradient(colors: [color.opacity(0.6), color], startPoint: .leading, endPoint: .trailing)

			Image(systemName: icon)
				.font(.system(size: 110))
				.foregroundStyle(.white.opacity(0.18))
				.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
				.padding(.top, 16)
				.offset(x: 24)

			VStack(alignment: .leading, spacing: 6) {
				HStack(spacing: 6) {
					Tag(text: trip.difficulty.title, systemImage: trip.difficulty.icon)
					
					if trip.isRealistic {
						Tag(text: "Realistic", systemImage: "location.fill")
					}
				}
				Text(trip.name)
					.font(.title.bold())
					.lineLimit(1)
				
				Text("\(trip.createdAt.formatted(date: .abbreviated, time: .omitted))")
					.font(.subheadline)
					.foregroundStyle(.white.opacity(0.85))
			}
			.foregroundStyle(.white)
			.padding(20)
		}
		.frame(height: height)
		.clipShape(.rect(cornerRadius: 22))
		.accessibilityElement(children: .combine)
	}
}

private struct Tag: View {
	let text: String
	let systemImage: String

	var body: some View {
		HStack(spacing: 4) {
			Image(systemName: systemImage)
			Text(text)
		}
		.font(.caption.weight(.semibold))
		.padding(.horizontal, 8)
		.padding(.vertical, 4)
		.background(.white.opacity(0.22), in: .capsule)
	}
}

#Preview {
	TripsView(store: TripStore(defaults: UserDefaults(suiteName: "preview")!))
}
