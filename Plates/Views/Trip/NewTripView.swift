//
//  NewTripView.swift
//  Plates
//

import SwiftData
import SwiftUI

struct NewTripView: View {
	let onCreate: (Trip) -> Void

	@AppStorage("homeState") private var homeStateCode = ""
	@Environment(\.dismiss) private var dismiss
	@Environment(\.modelContext) private var modelContext
	@Environment(\.self) private var environment

	@State private var name = "New Trip"
	@State private var difficulty: Trip.Difficulty = .medium
	@State private var isRealistic = false
	@State private var locator = StateLocator()
	@State private var color = Color.blue
	@State private var icon = Trip.defaultIcon
	
	@State private var showIcon = false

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
			ScrollView(.vertical) {
				VStack(alignment: .leading) {
					TripCover(trip: Trip(
						name: name,
						difficulty: difficulty,
						isRealistic: isRealistic,
						center: center ?? USState.all[0],
						colorIndex: 0,
						icon: icon,
						color: color.resolve(in: environment)
					))
					
					Text("TRIP DETAILS")
						.font(.subheadline)
						.foregroundStyle(Color.secondary)
						.padding(.top)
					
					VStack {
						RowItem(size: .small, icon: "pencil", label: "Name", color: .blue) {
							TextField("Name", text: $name, prompt: Text("Summer Road Trip"))
						}
						
						Divider()
						
						Button {
							showIcon = true
						} label: {
							RowItem(size: .small, icon: icon, label: "Icon", color: .brown) {
								Image(systemName: "chevron.right")
									.foregroundStyle(Color.secondary)
							}
						}
						.buttonStyle(.plain)
						
						Divider()
						
						ColorPicker(selection: $color) {
							RowItem(size: .small, icon: "circle", label: "Color", color: color) { }
						}
					}
					.section()
					
					Text("TRIP SETTINGS")
						.font(.subheadline)
						.foregroundStyle(Color.secondary)
						.padding(.top)
					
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
					}
					.section()
					
					Spacer()
				}
			}
			.padding(.horizontal)
			.navigationTitle("New Trip")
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
				PrimaryButton(title: "Start Trip", action: create)
					.disabled(center == nil)
			}
			.sheet(isPresented: $showIcon) {
				SymbolPicker(selection: $icon, color: color)
					.presentationDetents([.medium, .large])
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
		let tripCount = (try? modelContext.fetchCount(FetchDescriptor<Trip>())) ?? 0
		let trip = Trip(
			name: trimmed.isEmpty ? "Road Trip" : trimmed,
			difficulty: difficulty,
			isRealistic: isRealistic,
			center: center,
			colorIndex: tripCount,
			icon: icon,
			color: color.resolve(in: environment)
		)
		modelContext.insert(trip)
		dismiss()
		onCreate(trip)
	}
}

#Preview {
	NewTripView { _ in }
		.modelContainer(for: Trip.self, inMemory: true)
}
