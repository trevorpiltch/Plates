//
//  TripFormView.swift
//  Plates
//

import SwiftData
import SwiftUI

struct TripFormView: View {
	private let trip: Trip?
	private let onCreate: (Trip) -> Void

	@AppStorage("homeState") private var homeStateCode = ""
	@Environment(\.dismiss) private var dismiss
	@Environment(\.modelContext) private var modelContext
	@Environment(\.self) private var environment

	@State private var name: String
	@State private var difficulty: Trip.Difficulty
	@State private var isRealistic: Bool
	@State private var color: Color
	@State private var icon: String
	@State private var locator = StateLocator()

	@State private var showIcon = false
	@State private var confirmNewBoard = false

	init(onCreate: @escaping (Trip) -> Void) {
		trip = nil
		self.onCreate = onCreate
		_name = State(initialValue: "New Trip")
		_difficulty = State(initialValue: .medium)
		_isRealistic = State(initialValue: false)
		_color = State(initialValue: .blue)
		_icon = State(initialValue: Trip.defaultIcon)
	}

	init(editing trip: Trip) {
		self.trip = trip
		onCreate = { _ in }
		_name = State(initialValue: trip.name)
		_difficulty = State(initialValue: trip.difficulty)
		_isRealistic = State(initialValue: trip.isRealistic)
		_color = State(initialValue: trip.tint)
		_icon = State(initialValue: trip.icon)
	}

	private var isEditing: Bool { trip != nil }

	/// Archived trips keep their board; only the name, icon and color can change.
	private var isArchived: Bool { trip?.isActive == false }

	private var changesBoard: Bool {
		guard let trip else { return false }
		return difficulty != trip.difficulty || isRealistic != trip.isRealistic
	}

	private var center: USState? {
		if let trip, isRealistic == trip.isRealistic { return trip.center }
		if isRealistic {
			if case .found(let state) = locator.status { return state }
			return nil
		}
		return USState.byCode[homeStateCode]
	}

	var body: some View {
		NavigationStack {
			ScrollView(.vertical) {
				VStack(alignment: .leading) {
					TripCover(
						name: name,
						icon: icon,
						color: color,
						difficulty: difficulty,
						isRealistic: isRealistic,
						createdAt: trip?.createdAt ?? .now
					)

					SectionHeader("TRIP DETAILS")

					VStack {
						RowItem(size: .small, icon: "pencil", label: "Name", color: .blue) {
							TextField("Name", text: $name, prompt: Text("Summer Road Trip"))
						}

						Divider()

						Button {
							showIcon = true
						} label: {
							RowItem(size: .small, icon: icon, label: "Icon", color: .brown) {
								ChevronIndicator()
							}
						}
						.buttonStyle(.plain)

						Divider()

						ColorPicker(selection: $color) {
							RowItem(size: .small, icon: "circle", label: "Color", color: color)
						}
					}
					.section()

					SectionHeader("TRIP SETTINGS")

					VStack {
						RowItem(size: .small, icon: difficulty.icon, label: "Difficulty", color: difficulty.color) {
							Picker("Difficulty", selection: $difficulty) {
								ForEach(Trip.Difficulty.allCases) { Text($0.title).tag($0) }
							}
							.pickerStyle(.segmented)
						}

						Text(difficulty.detail)
							.font(.caption2)
							.foregroundStyle(Color.secondary)
							.multilineTextAlignment(.center)

						Divider()

						RowItem(size: .small, icon: "location", label: "Realistic Mode", color: .purple) {
							Toggle("", isOn: $isRealistic.animation())
						}

						Text("Center square is \(center?.name ?? "unknown")")
							.font(.caption2)
							.foregroundStyle(Color.secondary)
							.multilineTextAlignment(.center)

						if isArchived {
							Text("Activate this trip to change its board.")
								.font(.caption2)
								.foregroundStyle(Color.secondary)
								.multilineTextAlignment(.center)
						}
					}
					.section()
					.disabled(isArchived)

					Spacer()
				}
			}
			.padding(.horizontal)
			.navigationTitle(isEditing ? "Edit Trip" : "New Trip")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", systemImage: "xmark") { dismiss() }
				}
			}
			.onChange(of: isRealistic) { _, on in
				if on, !locator.hasResult { Task { await locator.locate() } }
			}
			.safeAreaInset(edge: .bottom) {
				PrimaryButton(title: isEditing ? "Save" : "Start Trip", action: submit)
					.disabled(center == nil)
			}
			.sheet(isPresented: $showIcon) {
				SymbolPicker(selection: $icon, color: color)
					.presentationDetents([.medium, .large])
			}
			.alert("Deal a new board?", isPresented: $confirmNewBoard) {
				Button("Cancel", role: .cancel) { }
				Button("Save", role: .destructive, action: save)
			} message: {
				Text("Changing the difficulty or realistic mode clears the plates you've spotted on this board.")
			}
		}
	}

	private var trimmedName: String {
		let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
		return trimmed.isEmpty ? "Road Trip" : trimmed
	}

	private func submit() {
		if trip == nil {
			create()
		} else if changesBoard {
			confirmNewBoard = true
		} else {
			save()
		}
	}

	private func create() {
		guard let center else { return }
		let trip = Trip(
			name: trimmedName,
			difficulty: difficulty,
			isRealistic: isRealistic,
			center: center,
			icon: icon,
			color: color.resolve(in: environment)
		)
		modelContext.insert(trip)
		dismiss()
		onCreate(trip)
	}

	private func save() {
		guard let trip, let center else { return }
		trip.name = trimmedName
		trip.icon = icon
		trip.color = color.resolve(in: environment)
		if changesBoard {
			trip.changeBoard(difficulty: difficulty, isRealistic: isRealistic, center: center)
		}
		dismiss()
	}
}

#Preview("New") {
	TripFormView { _ in }
		.modelContainer(for: Trip.self, inMemory: true)
}
