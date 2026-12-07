//
//  IntroView.swift
//  Plates
//

import SwiftUI

/// First launch: welcome page, then pick a home state.
struct OnboardingView: View {
	@Binding var homeStateCode: String
	let onDone: () -> Void

	@State private var showStatePicker = false

	var body: some View {
		NavigationStack {
			WelcomeView(buttonTitle: "Continue") { showStatePicker = true }
				.navigationDestination(isPresented: $showStatePicker) {
					HomeStatePage(homeStateCode: $homeStateCode, onDone: onDone)
				}
				.toolbar(.hidden, for: .navigationBar)
		}
	}
}

/// How-to-play page, also reachable from a trip's menu.
struct WelcomeView: View {
	var buttonTitle = "Done"
	let action: () -> Void

	private struct Step: Identifiable {
		let icon: String
		let color: Color
		let title: String
		let detail: String
		var id: String { title }
	}

	private let steps: [Step] = [
		.init(icon: "map.fill", color: .blue, title: "Plan a Trip", detail: "Name your trip and pick a difficulty. Each trip gets its own card."),
		.init(icon: "car.side.fill", color: .orange, title: "Spot a Plate", detail: "Watch the cars around you and tap a state on your card when you see it."),
		.init(icon: "square.grid.3x3.fill", color: .green, title: "Five in a Row", detail: "Across, down, or diagonal is a bingo. Your home state is the free center square."),
		.init(icon: "location.fill", color: .purple, title: "Realistic Mode", detail: "Uses your location so nearby states sit in the middle and far-off ones on the edges."),
	]

	var body: some View {
		ScrollView {
			VStack(spacing: 36) {
				Text("Welcome to Plates")
					.font(.largeTitle.bold())
					.multilineTextAlignment(.center)
					.padding(.top, 48)

				VStack(alignment: .leading, spacing: 24) {
					ForEach(steps) { step in
						HStack(alignment: .top, spacing: 16) {
							Image(systemName: step.icon)
								.font(.title)
								.foregroundStyle(step.color)
								.frame(width: 44)
							VStack(alignment: .leading, spacing: 2) {
								Text(step.title).font(.headline)
								Text(step.detail)
									.foregroundStyle(.secondary)
									.fixedSize(horizontal: false, vertical: true)
							}
						}
					}
				}
			}
			.padding(.horizontal, 32)
		}
		.safeAreaInset(edge: .bottom) {
			PrimaryButton(title: buttonTitle, action: action)
		}
	}
}

/// Asks for the home state, which becomes the free square on new cards.
private struct HomeStatePage: View {
	@Binding var homeStateCode: String
	let onDone: () -> Void

	var body: some View {
		StatePickerList(selection: $homeStateCode)
			.safeAreaInset(edge: .top, spacing: 0) {
				VStack(spacing: 6) {
					Image(systemName: "house.fill")
						.font(.largeTitle)
						.foregroundStyle(.tint)
					Text("Where's Home?")
						.font(.title.bold())
					Text("Your home state is the free center square on your cards.")
						.foregroundStyle(.secondary)
						.multilineTextAlignment(.center)
				}
				.padding(.horizontal, 32)
				.padding(.bottom, 12)
				.frame(maxWidth: .infinity)
				.background(Color(.systemGroupedBackground))
			}
			.safeAreaInset(edge: .bottom) {
				PrimaryButton(title: "Start Spotting", action: onDone)
					.disabled(homeStateCode.isEmpty)
					.padding(.top, 12)
					.background(Color(.systemGroupedBackground))
			}
	}
}

/// Searchable list of every state with a checkmark on the selection.
struct StatePickerList: View {
	@Binding var selection: String
	@State private var searchText = ""

	private var states: [USState] {
		USState.all
			.filter { searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText) || $0.code.localizedCaseInsensitiveContains(searchText) }
			.sorted { $0.name < $1.name }
	}

	var body: some View {
		List(states) { state in
			Button {
				selection = state.code
			} label: {
				HStack(spacing: 12) {
					StateIcon(state: state)
					Text(state.name)
						.foregroundStyle(.primary)
					Spacer()
					if selection == state.code {
						Image(systemName: "checkmark")
							.fontWeight(.semibold)
							.foregroundStyle(.tint)
					}
				}
				.contentShape(.rect)
			}
			.buttonStyle(.plain)
		}
		.searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search states")
		.overlay {
			if states.isEmpty { ContentUnavailableView.search(text: searchText) }
		}
	}
}

struct PrimaryButton: View {
	let title: String
	let action: () -> Void

	var body: some View {
		Button(action: action) {
			Text(title)
				.font(.headline)
				.frame(maxWidth: .infinity)
		}
		.buttonStyle(.borderedProminent)
		.controlSize(.large)
		.padding(.horizontal, 32)
		.padding(.bottom, 12)
	}
}

#Preview {
	OnboardingView(homeStateCode: .constant("")) {}
}
