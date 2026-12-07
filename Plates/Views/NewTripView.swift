//
//  NewTripView.swift
//  Plates
//

import SwiftUI

struct NewTripView: View {
	let store: TripStore
	let onCreate: (Trip) -> Void

	@AppStorage("homeState") private var homeStateCode = ""
	@Environment(\.dismiss) private var dismiss

	@State private var name = ""
	@State private var difficulty: Difficulty = .medium
	@State private var isRealistic = false
	@State private var locator = StateLocator()

	private var homeState: USState? { USState.byCode[homeStateCode] }

	private var center: USState? {
		if isRealistic {
			if case .found(let state) = locator.status { return state }
			return nil
		}
		return homeState
	}

	var body: some View {
		NavigationStack {
			Form {
				Section {
					TextField("Trip Name", text: $name, prompt: Text("Summer Road Trip"))
				}

				Section {
					Picker("Difficulty", selection: $difficulty) {
						ForEach(Difficulty.allCases) { Text($0.title).tag($0) }
					}
					.pickerStyle(.segmented)
				} header: {
					Text("Difficulty")
				} footer: {
					Text(difficulty.detail)
				}

				Section {
					Toggle("Realistic Mode", isOn: $isRealistic.animation())
					if isRealistic {
						LabeledContent("Center Square") { locationStatus }
					} else {
						LabeledContent("Center Square", value: homeState?.name ?? "None")
					}
				} footer: {
					Text(isRealistic
						 ? "Uses your location. The state you're in goes in the center, and plates from farther away sit toward the edges."
						 : "Your home state is the free center square.")
				}
			}
			.navigationTitle("New Trip")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", systemImage: "xmark") { dismiss() }
				}
				ToolbarItem(placement: .confirmationAction) {
					Button("Create", systemImage: "checkmark", action: create)
						.disabled(center == nil)
				}
			}
			.onChange(of: isRealistic) { _, on in
				if on, !locator.hasResult { Task { await locator.locate() } }
			}
		}
	}

	@ViewBuilder
	private var locationStatus: some View {
		switch locator.status {
		case .idle, .locating:
			ProgressView()
		case .found(let state):
			Text(state.name)
		case .failed(let message):
			HStack(spacing: 8) {
				Text(message).foregroundStyle(.red)
				Button("Retry") { Task { await locator.locate() } }
					.buttonStyle(.borderless)
			}
		}
	}

	private func create() {
		guard let center else { return }
		let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
		let trip = store.addTrip(
			name: trimmed.isEmpty ? "Road Trip" : trimmed,
			difficulty: difficulty,
			isRealistic: isRealistic,
			center: center
		)
		dismiss()
		onCreate(trip)
	}
}

#Preview {
	NewTripView(store: TripStore(defaults: UserDefaults(suiteName: "preview")!)) { _ in }
}
