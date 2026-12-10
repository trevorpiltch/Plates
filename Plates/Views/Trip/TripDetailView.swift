//
//  TripDetailView.swift
//  Plates
//

import SwiftData
import SwiftUI

struct TripDetailView: View {
	let trip: Trip

	@Environment(\.dismiss) private var dismiss
	@Environment(\.modelContext) private var modelContext
	
	@State private var celebration: Celebration?
	@State private var confirmRedeal = false
	@State private var confirmDelete = false
	@State private var showHelp = false

	var body: some View {
		if !trip.isDeleted {
			List {
				BingoGrid(trip: trip) { index in
					withAnimation(.snappy) {
						if let result = trip.toggle(at: index) {
							celebration = result
						}
					}
				}
			}
			.navigationTitle(trip.name)
			.toolbar {
				ToolbarItem(placement: .topBarTrailing) {
					Menu {
						Button("New board", systemImage: "arrow.clockwise") {
							confirmRedeal = true
						}
						
						Divider()
						
						if trip.isActive {
							Button("Archive Trip", systemImage: "archivebox") {
								trip.isActive = false
								try? modelContext.save()
							}
						}
						else {
							Button("Activate Trip", systemImage: "arrow.uturn.forward") {
								trip.isActive = true
								try? modelContext.save()
							}
						}
						
						Button("Delete Trip", systemImage: "trash") {
							confirmDelete = true
						}
					} label: {
						Label("More", systemImage: "ellipsis")
					}
				}
			}
			.alert("Create a new board?", isPresented: $confirmRedeal) {
				Button("Cancel", role: .cancel) {
					confirmRedeal = false
				}
				
				Button("Yes", role: .destructive) {
					trip.redeal()
				}
			} message: {
				Text("Plates you've spotted on this board will be cleared.")
			}
			.alert("Delete \(trip.name)?", isPresented: $confirmDelete) {
				Button("Cancel", role: .cancel) {
					confirmDelete = false
				}
				
				Button("Yes", role: .destructive) {
					dismiss()
					modelContext.delete(trip)
				}
			} message: {
				Text("Are you sure? This action cannot be undone.")
			}
			.sheet(item: $celebration) { celebration in
				CelebrationView(celebration: celebration)
			}
			.sensoryFeedback(trigger: trip.spottedCount) { old, new in
				new > old ? .impact(weight: .medium) : .impact(weight: .light)
			}
			.sensoryFeedback(.success, trigger: trip.completedLines.count) { old, new in new > old }
		}
	}
}
