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
					Text("TRIPS")
						.font(.subheadline)
						.foregroundStyle(Color.secondary)
					
					VStack {
						NavigationLink {
							StatePickerList(selection: $homeStateCode)
								.navigationTitle("Home State")
								.navigationBarTitleDisplayMode(.inline)
						} label: {
							RowItem(size: .small, icon: "house", label: "Set home state", color: Color.accentColor) {
								Image(systemName: "chevron.right")
									.foregroundStyle(Color.secondary)
							}
						}
					}
					.section()
					.foregroundStyle(Color(uiColor: .label))
					.padding(.bottom, 16)
					
					Text("HELP")
						.font(.subheadline)
						.foregroundStyle(Color.secondary)
					
					VStack(alignment: .leading) {
						Button {
							showOnboarding = true
						} label: {
							RowItem(size: .small, icon: "app.dashed", label: "Show Onboarding", color: Color(uiColor: .label)) {
								Image(systemName: "chevron.right")
									.foregroundStyle(Color.secondary)
							}
						}
						
						Divider()
						
						Button {
							
						} label: {
							RowItem(size: .small, icon: "ladybug", label: "Submit bug", color: .red) {
								Image(systemName: "arrow.up.forward.app.fill")
									.foregroundStyle(Color.secondary)
							}
						}
					}
					.section()
					.foregroundStyle(Color(uiColor: .label))
					
					Spacer()
					
					HStack {
						Spacer()
						
						Link(destination: URL(string: "https://trevorpiltch.com")!) {
							Text("Made by Trevor, with Caffeine.")
								.foregroundStyle(Color.secondary)
						}
						
						Spacer()
					}
				}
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
