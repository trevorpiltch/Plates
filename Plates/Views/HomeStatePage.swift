//
//  HomeStatePage.swift
//  Plates
//
//  Created by Trevor Piltch on 12/6/26.
//


import SwiftUI

struct StatePickerList: View {
	@Environment(\.dismiss) private var dismiss
	
	@Binding var selection: String
	@State private var searchText = ""

	private var states: [USState] {
		USState.all
			.filter {
				searchText.isEmpty ||
				$0.name.localizedCaseInsensitiveContains(searchText) ||
				$0.code.localizedCaseInsensitiveContains(searchText)
			}
			.sorted {
				$0.name < $1.name
			}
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
			if states.isEmpty {
				ContentUnavailableView.search(text: searchText)
			}
		}
		.navigationTitle("Home State")
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .topBarLeading) {
				Button {
					dismiss()
				} label: {
					Image(systemName: "xmark")
				}
			}
		}
	}
}


#Preview {
	NavigationStack {
		StatePickerList(selection: .constant("ME"))
	}
}
