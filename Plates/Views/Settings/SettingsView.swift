//
//  SettingsView.swift
//  Plates
//

import SwiftUI

struct SettingsView: View {
	@Environment(\.dismiss) private var dismiss

	@AppStorage("homeState") private var homeStateCode = ""
	@AppStorage("showOnboarding") private var showOnboarding = false

	var body: some View {
		NavigationStack {
			ScrollView(.vertical) {
				VStack(alignment: .leading) {
					SectionHeader("TRIPS")

					NavigationLink {
						StatePickerList(selection: $homeStateCode)
					} label: {
						RowItem(size: .small, icon: "house", label: "Set home state", color: .accentColor) {
							ChevronIndicator()
						}
					}
					.section()

					SectionHeader("HELP")

					Button {
						showOnboarding = true
					} label: {
						RowItem(size: .small, icon: "app.dashed", label: "Show Onboarding", color: .primary) {
							ChevronIndicator()
						}
					}
					.section()

					Link(destination: URL(string: "https://trevorpiltch.com")!) {
						Text("Made by Trevor, with Caffeine.")
							.foregroundStyle(.secondary)
					}
					.frame(maxWidth: .infinity)
					.padding(.top, 24)
				}
				.foregroundStyle(.primary)
			}
			.padding(.horizontal)
			.navigationTitle("Settings")
			.toolbar {
				ToolbarItem(placement: .topBarLeading) {
					Button("Close", systemImage: "xmark") {
						dismiss()
					}
				}
			}
		}
	}
}

#Preview {
	SettingsView()
}
