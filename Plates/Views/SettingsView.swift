//
//  SettingsView.swift
//  Plates
//

import SwiftUI

struct SettingsView: View {
	@AppStorage("homeState") private var homeStateCode = ""
	@Environment(\.dismiss) private var dismiss

	var body: some View {
		NavigationStack {
			Form {
				Section {
					NavigationLink {
						StatePickerList(selection: $homeStateCode)
							.navigationTitle("Home State")
							.navigationBarTitleDisplayMode(.inline)
					} label: {
						LabeledContent("Home State", value: USState.byCode[homeStateCode]?.name ?? "None")
					}
				} footer: {
					Text("Your home state is the free center square on new trips. Realistic trips use the state you're in instead.")
				}
			}
			.navigationTitle("Settings")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .confirmationAction) {
					Button("Done", systemImage: "checkmark") { dismiss() }
				}
			}
		}
	}
}

#Preview {
	SettingsView()
}
