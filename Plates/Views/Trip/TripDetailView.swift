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
	@Environment(\.accessibilityReduceMotion) private var reduceMotion

	@State private var confetti: ConfettiBurst?
	/// Ticks a few times after a blackout for an extra drumroll of haptics.
	@State private var blackoutBeat = 0
	@State private var confirmRedeal = false
	@State private var confirmDelete = false
	@State private var showEdit = false

	var body: some View {
		if !trip.isDeleted {
			List {
				if !trip.isActive {
					ArchivedBanner {
						withAnimation { setActive(true) }
					}
				}

				BingoGrid(trip: trip) { index in
					let result = withAnimation(.snappy) { trip.toggle(at: index) }
					if let result { celebrate(result) }
				}
				.disabled(!trip.isActive)
				.opacity(trip.isActive ? 1 : 0.55)
			}
			.navigationTitle(trip.name)
			.toolbar {
				ToolbarItem(placement: .topBarTrailing) {
					Menu {
						Button("Edit Trip", systemImage: "pencil") {
							showEdit = true
						}

						Button("New board", systemImage: "arrow.clockwise") {
							confirmRedeal = true
						}
						.disabled(!trip.isActive)
						
						Divider()
						
						if trip.isActive {
							Button("Archive Trip", systemImage: "archivebox") {
								withAnimation { setActive(false) }
							}
						}
						else {
							Button("Activate Trip", systemImage: "arrow.uturn.forward") {
								withAnimation { setActive(true) }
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
			.sheet(isPresented: $showEdit) {
				TripFormView(editing: trip)
			}
			.overlay {
				if let confetti, !reduceMotion {
					ConfettiView(intensity: confetti.intensity) {
						self.confetti = nil
					}
					.id(confetti.id)
					.ignoresSafeArea()
				}
			}
			.sensoryFeedback(trigger: trip.spottedCount) { old, new in
				new > old ? .impact(weight: .medium) : .impact(weight: .light)
			}
			.sensoryFeedback(.success, trigger: confetti?.id) { _, new in new != nil }
			.sensoryFeedback(.impact(weight: .heavy, intensity: 1), trigger: blackoutBeat)
		}
	}

	private func setActive(_ isActive: Bool) {
		trip.isActive = isActive
		try? modelContext.save()
	}

	private func celebrate(_ celebration: Celebration) {
		confetti = ConfettiBurst(celebration: celebration)
		AccessibilityNotification.Announcement(celebration.announcement).post()

		guard celebration == .blackout else { return }
		Task {
			for _ in 0..<3 {
				try? await Task.sleep(for: .milliseconds(160))
				blackoutBeat += 1
			}
		}
	}
}

/// Explains why an archived trip's board is locked, with a shortcut to reactivate it.
private struct ArchivedBanner: View {
	let onActivate: () -> Void

	var body: some View {
		HStack(spacing: 12) {
			Image(systemName: "archivebox.fill")
				.font(.title3)
				.foregroundStyle(.secondary)

			VStack(alignment: .leading, spacing: 2) {
				Text("Archived")
					.font(.headline)
				Text("Activate this trip to keep spotting plates.")
					.font(.subheadline)
					.foregroundStyle(.secondary)
			}

			Spacer(minLength: 0)

			Button("Activate", action: onActivate)
				.buttonStyle(.bordered)
		}
	}
}

/// One confetti burst. A new id restarts the animation, even for back-to-back bingos.
private struct ConfettiBurst: Identifiable, Equatable {
	let id = UUID()
	let celebration: Celebration

	var intensity: ConfettiView.Intensity {
		celebration == .blackout ? .blackout : .bingo
	}
}

private extension Celebration {
	/// Read out by VoiceOver, since the confetti itself is purely visual.
	var announcement: String {
		switch self {
		case .blackout: String(localized: "Blackout! Every plate on the card.")
		case .bingo(1): String(localized: "Bingo! Five in a row.")
		case .bingo(let lines): String(localized: "Bingo! That's \(lines) lines on this card.")
		}
	}
}
