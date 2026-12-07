//
//  TripDetailView.swift
//  Plates
//

import SwiftUI

struct TripDetailView: View {
	@Bindable var store: TripStore
	let tripID: Trip.ID

	@Environment(\.dismiss) private var dismiss
	@State private var confirmRedeal = false
	@State private var confirmDelete = false
	@State private var showHelp = false

	var body: some View {
		if let trip = store.trip(id: tripID) {
			List {
				Section {
					TripCover(trip: trip)
						.listRowInsets(EdgeInsets())
						.listRowBackground(Color.clear)
				}

				Section {
					BingoGrid(trip: trip) { index in
						withAnimation(.snappy) { store.toggle(tripID: tripID, at: index) }
					}
					.listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
				} header: {
					Text("Your Card")
				} footer: {
					Text(trip.isRealistic
						 ? "Nearby states are closest to the center. The farther out a square is, the farther that plate traveled."
						 : "Tap a plate when you spot it. Five in a row across, down, or diagonally is a bingo.")
				}
			}
			.navigationTitle(trip.name)
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .topBarTrailing) {
					Menu {
						Button("How to Play", systemImage: "questionmark.circle") { showHelp = true }
						Button("Deal New Card", systemImage: "arrow.clockwise") { confirmRedeal = true }
						Divider()
						Button("Delete Trip", systemImage: "trash", role: .destructive) { confirmDelete = true }
					} label: {
						Label("More", systemImage: "ellipsis")
					}
				}
			}
			.confirmationDialog("Deal a new card?", isPresented: $confirmRedeal, titleVisibility: .visible) {
				Button("Deal New Card", role: .destructive) {
					withAnimation { store.redeal(tripID: tripID) }
				}
			} message: {
				Text("Plates you've spotted on this card will be cleared.")
			}
			.confirmationDialog("Delete \(trip.name)?", isPresented: $confirmDelete, titleVisibility: .visible) {
				Button("Delete Trip", role: .destructive) {
					dismiss()
					store.delete(tripID: tripID)
				}
			}
			.sheet(isPresented: $showHelp) {
				WelcomeView { showHelp = false }
			}
			.sheet(item: $store.celebration) { celebration in
				CelebrationView(celebration: celebration)
			}
			.sensoryFeedback(trigger: trip.spottedCount) { old, new in
				new > old ? .impact(weight: .medium) : .impact(weight: .light)
			}
			.sensoryFeedback(.success, trigger: trip.completedLines.count) { old, new in new > old }
		}
	}
}

// MARK: - Grid

private struct BingoGrid: View {
	let trip: Trip
	let onTap: (Int) -> Void

	private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: Trip.size)

	var body: some View {
		let winners = trip.winningIndices
		LazyVGrid(columns: columns, spacing: 8) {
			ForEach(Array(trip.cells.enumerated()), id: \.element.id) { index, cell in
				Button {
					onTap(index)
				} label: {
					BingoTile(cell: cell, isRealistic: trip.isRealistic, isWinning: winners.contains(index))
				}
				.buttonStyle(.plain)
				.allowsHitTesting(!cell.isFree)
				.accessibilityLabel(cell.isFree ? "\(cell.displayName), free space" : cell.displayName)
				.accessibilityValue(cell.isMarked ? "Spotted" : "Not spotted")
				.accessibilityAddTraits(cell.isMarked ? .isSelected : [])
			}
		}
	}
}

private struct BingoTile: View {
	let cell: BingoCell
	let isRealistic: Bool
	let isWinning: Bool

	private var tint: Color { cell.isFree ? .platesGreen : (cell.state?.tint ?? .gray) }

	var body: some View {
		VStack(spacing: 2) {
			Text(cell.code)
				.font(.system(.title3, design: .rounded).weight(.bold))
				.fixedSize()
			if cell.isFree {
				HStack(spacing: 2) {
					Image(systemName: isRealistic ? "location.fill" : "house.fill")
					Text(isRealistic ? "Here" : "Home")
				}
				.font(.system(size: 9, weight: .semibold))
				.fixedSize()
			} else {
				Text(cell.displayName)
					.font(.system(size: 9, weight: .medium))
					.lineLimit(1)
					.minimumScaleFactor(0.6)
			}
		}
		.padding(.horizontal, 3)
		.foregroundStyle(cell.isMarked ? .white : tint)
		.frame(maxWidth: .infinity)
		.frame(height: 62)
		.background(
			cell.isMarked ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(tint.opacity(0.12)),
			in: .rect(cornerRadius: 12)
		)
		.overlay(alignment: .topTrailing) {
			if cell.foundAt != nil {
				Image(systemName: "checkmark.circle.fill")
					.font(.caption)
					.foregroundStyle(.white)
					.padding(4)
					.transition(.scale.combined(with: .opacity))
			}
		}
		.overlay {
			RoundedRectangle(cornerRadius: 12)
				.strokeBorder(.yellow, lineWidth: isWinning ? 3 : 0)
		}
		.contentShape(.rect(cornerRadius: 12))
	}
}
