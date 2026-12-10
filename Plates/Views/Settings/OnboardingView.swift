//
//  IntroView.swift
//  Plates
//

import SwiftUI

struct OnboardingView: View {
	@Binding var homeStateCode: String
	let onDone: () -> Void
	
	@State private var showStatePicker = false
	
	private struct Step: Identifiable {
		let icon: String
		let color: Color
		let title: String
		let detail: String
		var id: String { title }
	}
	
	private let steps: [Step] = [
		.init(icon: "map.fill", color: .blue, title: "Plan a Trip", detail: "Name your trip and pick a difficulty."),
		.init(icon: "car.side.fill", color: .orange, title: "Spot a Plate", detail: "Watch the cars around you and tap a state on your card when you see it."),
		.init(icon: "square.grid.3x3.fill", color: .green, title: "Five in a Row", detail: "Across, down, or diagonal is a bingo. Your home state is the free center square."),
		.init(icon: "location.fill", color: .purple, title: "Realistic Mode", detail: "Uses your location so nearby states sit in the middle and far-off ones on the edges."),
	]
	
	var body: some View {
		VStack(alignment: .leading) {
			Text("Plates")
				.font(.largeTitle)
				.bold()
				.foregroundStyle(LinearGradient(colors: [.accentColor, .accentColor.opacity(0.5)], startPoint: .leading, endPoint: .trailing))
				.padding(.top)
			
			Text("License plate bingo designed to keep you (or your kids) entertained on a long car ride. Or just keep track of your city's summer tourists.")
			
			VStack(alignment: .leading, spacing: 24) {
				ForEach(steps) { step in
					HStack(alignment: .top, spacing: 16) {
						ZStack {
							Circle()
								.frame(width: 44)
								.foregroundStyle(step.color.opacity(0.5))
							
							Image(systemName: step.icon)
								.foregroundStyle(step.color)
								.frame(width: 44)
						}
						
						VStack(alignment: .leading, spacing: 2) {
							Text(step.title)
								.font(.headline)
							
							Text(step.detail)
								.font(.subheadline)
								.foregroundStyle(.secondary)
								.fixedSize(horizontal: false, vertical: true)
						}
					}
				}
			}
			
			Spacer()
			
			if homeStateCode.isEmpty {
				PrimaryButton(title: "Set Home State") {
					showStatePicker = true
				}
			}
			else {
				PrimaryButton(title: "Get Started") {
					onDone()
				}
			}
		}
		.padding(.horizontal, 16)
		.sheet(isPresented: $showStatePicker) {
			NavigationStack {
				StatePickerList(selection: $homeStateCode)
			}
		}
	}
}



#Preview {
	@Previewable @State var code = ""
	
	OnboardingView(homeStateCode: $code) {}
}
